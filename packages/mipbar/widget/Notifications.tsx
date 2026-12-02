import Gio from "gi://Gio"
import GLib from "gi://GLib"
import Gtk from "gi://Gtk?version=4.0"
import Pango from "gi://Pango"
import { createState, With } from "ags"
import { execAsync } from "ags/process"
import {
  displayedImagePath,
  isScreenshot,
  plainText,
  relativeTime,
  themedIcon,
} from "../state/notification"
import {
  clearNotifications,
  lastCapturePath,
  notifications,
  SHOT_ANNOTATE,
  SHOT_REVEAL,
} from "../state/notifications"

type CopyResult = "done" | "missing" | "error"

type IconButtonProps = {
  icon: string
  label: string
  onClicked: () => void
  hexpand?: boolean
}

function IconButton({
  icon,
  label,
  onClicked,
  hexpand = false,
}: IconButtonProps) {
  return (
    <button
      class="ActionSmall IconAction"
      hexpand={hexpand}
      tooltipText={label}
      onClicked={onClicked}
      $={(self: Gtk.Button) =>
        self.update_property([Gtk.AccessibleProperty.LABEL], [label])
      }
    >
      <image iconName={icon} />
    </button>
  )
}

type CopyButtonProps = {
  icon: string
  label: string
  onCopy: () => Promise<CopyResult>
}

function CopyButton({ icon, label, onCopy }: CopyButtonProps) {
  const [result, setResult] = createState<CopyResult | null>(null)
  let timer: ReturnType<typeof setTimeout> | null = null

  const shownIcon = (value: CopyResult | null) => {
    if (value === "done") return "object-select-symbolic"
    if (value === "missing" || value === "error") return "dialog-warning-symbolic"
    return icon
  }

  const shownLabel = (value: CopyResult | null) => {
    if (value === "done") return "Gekopieerd"
    if (value === "missing") return "Bestand weg"
    if (value === "error") return "Kopiëren mislukt"
    return label
  }

  return (
    <button
      class="ActionSmall IconAction"
      hexpand
      tooltipText={result(shownLabel)}
      onClicked={async () => {
        const value = await onCopy()
        setResult(value)
        if (timer !== null) clearTimeout(timer)
        timer = setTimeout(
          () => setResult(null),
          value === "done" ? 1500 : 2500,
        )
      }}
      $={(self: Gtk.Button) => {
        self.update_property([Gtk.AccessibleProperty.LABEL], [label])
        self.connect("destroy", () => {
          if (timer !== null) clearTimeout(timer)
        })
      }}
    >
      <image iconName={result(shownIcon)} />
    </button>
  )
}

function imageMimeType(path: string): string {
  try {
    const info = Gio.File.new_for_path(path).query_info(
      "standard::content-type",
      Gio.FileQueryInfoFlags.NONE,
      null,
    )
    const type = info.get_content_type()
    if (type !== null && type !== "" && type !== "application/octet-stream") {
      return type
    }
  } catch {}

  const extension = path.slice(path.lastIndexOf(".") + 1).toLowerCase()
  if (extension === "jpg" || extension === "jpeg") return "image/jpeg"
  if (extension === "webp") return "image/webp"
  if (extension === "gif") return "image/gif"
  if (extension === "avif") return "image/avif"
  if (extension === "svg") return "image/svg+xml"
  return "image/png"
}

export default function Notifications() {
  const [now, setNow] = createState(Date.now())
  let popoverRef: Gtk.Popover | null = null

  return (
    <menubutton class="StatusIcon BarIcon Notifications" tooltipText="Notificaties">
      <label label="󰂚" />
      <popover
        $={(self: Gtk.Popover) => {
          popoverRef = self
          self.connect("notify::visible", () => {
            if (self.get_visible()) setNow(Date.now())
          })
        }}
      >
        <box orientation={Gtk.Orientation.VERTICAL} class="NotificationsPopover">
          <box class="NotificationPopoverHeader">
            <label label="MELDINGEN" hexpand halign={Gtk.Align.START} />
            <button
              class="NotificationClear"
              tooltipText="Alles wissen"
              visible={notifications((list) => list.length > 0)}
              onClicked={() => clearNotifications()}
            >
              <label label="✕" />
            </button>
          </box>

          <With value={notifications}>
            {(list) => {
              if (list.length === 0) {
                return (
                  <label
                    class="NotificationEmpty"
                    label="Geen recente notificaties"
                    halign={Gtk.Align.START}
                  />
                )
              }

              return (
                <Gtk.ScrolledWindow
                  $={(self: Gtk.ScrolledWindow) => {
                    self.set_policy(
                      Gtk.PolicyType.NEVER,
                      Gtk.PolicyType.AUTOMATIC,
                    )
                    self.set_propagate_natural_height(true)
                    self.set_max_content_height(420)
                    self.set_min_content_height(80)
                  }}
                >
                  <box
                    orientation={Gtk.Orientation.VERTICAL}
                    class="NotificationList"
                    spacing={6}
                  >
                    {list.map((n) => {
                      const capture = lastCapturePath()
                      const path = displayedImagePath(n, capture)
                      const hasImage =
                        path !== "" &&
                        GLib.file_test(path, GLib.FileTest.EXISTS)

                      const reveal = () => {
                        popoverRef?.popdown()
                        execAsync([SHOT_REVEAL, path]).catch(() => {})
                      }

                      const annotate = () => {
                        popoverRef?.popdown()
                        execAsync([SHOT_ANNOTATE, path]).catch(() => {})
                      }

                      const copy = async (
                        imageFile: boolean,
                      ): Promise<CopyResult> => {
                        if (
                          path === "" ||
                          !GLib.file_test(path, GLib.FileTest.EXISTS)
                        ) {
                          return "missing"
                        }

                        try {
                          if (imageFile) {
                            await execAsync([
                              "sh",
                              "-c",
                              'exec wl-copy --type "$1" < "$2"',
                              "sh",
                              imageMimeType(path),
                              path,
                            ])
                          } else {
                            await execAsync(["wl-copy", path])
                          }
                          return "done"
                        } catch {
                          return "error"
                        }
                      }

                      const icon = themedIcon(n)
                      const image = hasImage ? (
                        <Gtk.Picture
                          class="NotificationImage"
                          hexpand
                          canShrink
                          contentFit={Gtk.ContentFit.CONTAIN}
                          heightRequest={140}
                          $={(self: Gtk.Picture) =>
                            self.set_file(Gio.File.new_for_path(path))
                          }
                        />
                      ) : null

                      const content = (
                        <box
                          orientation={Gtk.Orientation.VERTICAL}
                          class="NotificationBody"
                        >
                          <box class="NotificationHead">
                            {icon !== null && (
                              <image
                                class="NotificationAppIcon"
                                iconName={icon}
                              />
                            )}
                            <label
                              class="NotificationApp"
                              label={n.appName || "Melding"}
                              hexpand
                              halign={Gtk.Align.START}
                              ellipsize={Pango.EllipsizeMode.END}
                            />
                            <label
                              class="NotificationTime"
                              label={now((t) => relativeTime(n.receivedAt, t))}
                              halign={Gtk.Align.END}
                            />
                          </box>
                          <label
                            class="NotificationSummary"
                            label={n.summary}
                            wrap
                            xalign={0}
                            halign={Gtk.Align.START}
                          />
                          {n.body !== "" && (
                            <label
                              class="NotificationText"
                              label={plainText(n.body)}
                              wrap
                              xalign={0}
                              halign={Gtk.Align.START}
                            />
                          )}
                          {image}
                        </box>
                      )

                      return (
                        <box
                          orientation={Gtk.Orientation.VERTICAL}
                          class="NotificationCard"
                        >
                          {isScreenshot(n) ? (
                            <button
                              class="NotificationButton"
                              hexpand
                              onClicked={reveal}
                            >
                              {content}
                            </button>
                          ) : (
                            content
                          )}
                          {isScreenshot(n) && (
                            <box class="NotificationActions" spacing={8}>
                              <IconButton
                                icon="view-reveal-symbolic"
                                label="Tonen"
                                hexpand
                                onClicked={reveal}
                              />
                              <IconButton
                                icon="document-edit-symbolic"
                                label="Bewerken"
                                hexpand
                                onClicked={annotate}
                              />
                            </box>
                          )}
                          {hasImage && (
                            <box class="NotificationCopyActions" spacing={8}>
                              <CopyButton
                                icon="edit-copy-symbolic"
                                label="Pad kopiëren"
                                onCopy={() => copy(false)}
                              />
                              <CopyButton
                                icon="image-x-generic-symbolic"
                                label="Afbeelding kopiëren"
                                onCopy={() => copy(true)}
                              />
                            </box>
                          )}
                        </box>
                      )
                    })}
                  </box>
                </Gtk.ScrolledWindow>
              )
            }}
          </With>
        </box>
      </popover>
    </menubutton>
  )
}
