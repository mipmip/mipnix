#!/usr/bin/env python3

import os
import re
import sys
import tempfile
from pathlib import Path

TUNING = Path(
    sys.argv[1] if len(sys.argv) > 1
    else Path.home() / "mipnix/modules/HOSTS/delliebellie-laptop/ov01a10.yaml"
)
WORKDIR = Path(tempfile.mkdtemp(prefix="camtune-"))
os.environ["LIBCAMERA_IPA_CONFIG_PATH"] = str(WORKDIR)
os.environ.setdefault("LIBCAMERA_LOG_LEVELS", "*:ERROR")

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gst", "1.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GdkPixbuf", "2.0")
from gi.repository import Gdk, GdkPixbuf, GLib, Gst, Gtk

RGB2YCBCR = (
    (0.256788235294, 0.504129411765, 0.0979058823529),
    (-0.148223529412, -0.290992156863, 0.439215686275),
    (0.439215686275, -0.367788235294, -0.0714274509804),
)
YCBCR2RGB = (
    (1.16438356164, 0, 1.59602678571),
    (1.16438356164, -0.391762290094, -0.812967647235),
    (1.16438356164, 2.01723214285, 0),
)

TEMPLATE = """%YAML 1.1
---
version: 1
algorithms:
  - BlackLevel:
      blackLevel: {black}
  - Awb:
  - Ccm:
      ccms:
        - ct: 6500
          ccm: [ {r0:.4f}, {r1:.4f}, {r2:.4f},
                 {g0:.4f}, {g1:.4f}, {g2:.4f},
                 {b0:.4f}, {b1:.4f}, {b2:.4f} ]
  - Adjust:
  - Agc:
...
"""


def matmul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def diag(x, y, z):
    return [[x, 0, 0], [0, y, 0], [0, 0, z]]


def saturation_matrix(sat):
    return matmul(matmul(YCBCR2RGB, diag(1, sat, sat)), RGB2YCBCR)


def ccm(sat, red, blue):
    return matmul(saturation_matrix(sat), diag(red, 1, blue))


def render(black, sat, red, blue):
    m = ccm(sat, red, blue)
    return TEMPLATE.format(
        black=int(black),
        r0=m[0][0], r1=m[0][1], r2=m[0][2],
        g0=m[1][0], g1=m[1][1], g2=m[1][2],
        b0=m[2][0], b1=m[2][1], b2=m[2][2],
    )


def load():
    text = TUNING.read_text() if TUNING.exists() else ""
    black = re.search(r"blackLevel:\s*(\d+)", text)
    black = int(black.group(1)) if black else 4096
    found = re.search(r"ccm:\s*\[([^\]]*)\]", text)
    if not found:
        return black, 1.0, 1.0, 1.0
    v = [float(x) for x in found.group(1).replace(",", " ").split()]
    m = [v[0:3], v[3:6], v[6:9]]
    base = saturation_matrix(0)
    step = [[a - b for a, b in zip(r1, r0)] for r1, r0 in zip(saturation_matrix(1), base)]
    sat = (m[0][1] - base[0][1]) / step[0][1]
    s = saturation_matrix(sat)
    return black, sat, m[0][0] / s[0][0], m[2][2] / s[2][2]


class CamTune(Gtk.Window):
    def __init__(self):
        super().__init__(title="camtune ov01a10")
        self.set_default_size(960, 720)
        self.connect("destroy", self.quit)

        black, sat, red, blue = load()
        self.restart_id = 0
        self.pipeline = None
        self.src = None
        self.frame = None

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        box.set_border_width(8)
        self.add(box)
        self.view = Gtk.DrawingArea()
        self.view.connect("draw", self.on_draw)
        box.pack_start(self.view, True, True, 0)

        grid = Gtk.Grid(column_spacing=12, row_spacing=6)
        box.pack_start(grid, False, False, 0)

        self.sat = self.slider(grid, 0, "Saturation", 0.0, 3.0, 0.05, sat, 2)
        self.sat.connect("value-changed", self.on_sat)

        self.black = self.slider(grid, 1, "Black level", 0, 8192, 64, black, 0)
        self.black.connect("value-changed", self.on_restart)

        self.red = self.slider(grid, 2, "White balance red", 0.5, 2.0, 0.01, red, 2)
        self.red.connect("value-changed", self.on_restart)

        self.blue = self.slider(grid, 3, "White balance blue", 0.5, 2.0, 0.01, blue, 2)
        self.blue.connect("value-changed", self.on_restart)

        buttons = Gtk.Box(spacing=6)
        box.pack_start(buttons, False, False, 0)
        reset = Gtk.Button(label="Reset to file")
        reset.connect("clicked", self.on_reset)
        buttons.pack_start(reset, False, False, 0)
        save = Gtk.Button(label="Save")
        save.connect("clicked", self.on_save)
        buttons.pack_end(save, False, False, 0)
        self.status = Gtk.Label(label=str(TUNING), xalign=0)
        buttons.pack_start(self.status, True, True, 0)

        self.start()

    def slider(self, grid, row, label, lo, hi, step, value, digits):
        grid.attach(Gtk.Label(label=label, xalign=0), 0, row, 1, 1)
        scale = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, lo, hi, step)
        scale.set_digits(digits)
        scale.set_value(value)
        scale.set_hexpand(True)
        grid.attach(scale, 1, row, 1, 1)
        return scale

    def write_workfile(self):
        simple = WORKDIR / "simple"
        simple.mkdir(exist_ok=True)
        (simple / "ov01a10.yaml").write_text(render(self.black.get_value(), 1.0, self.red.get_value(), self.blue.get_value()))

    def start(self):
        self.write_workfile()
        self.pipeline = Gst.parse_launch(
            "libcamerasrc name=src ! videoconvert ! video/x-raw,format=RGBA "
            "! appsink name=sink emit-signals=true max-buffers=1 drop=true sync=false"
        )
        self.src = self.pipeline.get_by_name("src")
        self.pipeline.get_by_name("sink").connect("new-sample", self.on_sample)
        bus = self.pipeline.get_bus()
        bus.add_signal_watch()
        bus.connect("message::error", self.on_error)
        self.src.set_property("saturation", self.sat.get_value())
        self.pipeline.set_state(Gst.State.PLAYING)

    def stop(self):
        if self.pipeline is None:
            return
        self.pipeline.set_state(Gst.State.NULL)
        self.pipeline.get_bus().remove_signal_watch()
        self.pipeline = None
        self.src = None

    def restart(self):
        self.restart_id = 0
        self.status.set_text("restarting camera...")
        self.stop()
        self.start()
        self.status.set_text(str(TUNING))
        return False

    def on_sample(self, sink):
        sample = sink.emit("pull-sample")
        caps = sample.get_caps().get_structure(0)
        width = caps.get_value("width")
        height = caps.get_value("height")
        buffer = sample.get_buffer()
        data = GLib.Bytes.new(buffer.extract_dup(0, buffer.get_size()))
        pixbuf = GdkPixbuf.Pixbuf.new_from_bytes(
            data, GdkPixbuf.Colorspace.RGB, True, 8, width, height, width * 4
        )
        GLib.idle_add(self.show_frame, pixbuf)
        return Gst.FlowReturn.OK

    def show_frame(self, pixbuf):
        self.frame = pixbuf
        self.view.queue_draw()
        return False

    def on_draw(self, widget, cr):
        if self.frame is None:
            return False
        area_w = widget.get_allocated_width()
        area_h = widget.get_allocated_height()
        scale = min(area_w / self.frame.get_width(), area_h / self.frame.get_height())
        cr.translate(
            (area_w - self.frame.get_width() * scale) / 2,
            (area_h - self.frame.get_height() * scale) / 2,
        )
        cr.scale(scale, scale)
        Gdk.cairo_set_source_pixbuf(cr, self.frame, 0, 0)
        cr.paint()
        return False

    def on_sat(self, scale):
        if self.src is not None:
            self.src.set_property("saturation", scale.get_value())

    def on_restart(self, _scale):
        if self.restart_id:
            GLib.source_remove(self.restart_id)
        self.restart_id = GLib.timeout_add(500, self.restart)

    def on_reset(self, _button):
        black, sat, red, blue = load()
        self.sat.set_value(sat)
        self.black.set_value(black)
        self.red.set_value(red)
        self.blue.set_value(blue)

    def on_save(self, _button):
        TUNING.write_text(render(
            self.black.get_value(),
            self.sat.get_value(),
            self.red.get_value(),
            self.blue.get_value(),
        ))
        self.status.set_text(f"saved {TUNING.name}, rebuild to apply")

    def on_error(self, _bus, message):
        err, _ = message.parse_error()
        self.status.set_text(f"error: {err.message}")

    def quit(self, *_):
        self.stop()
        Gtk.main_quit()


def main():
    Gst.init(None)
    CamTune().show_all()
    Gtk.main()


if __name__ == "__main__":
    main()
