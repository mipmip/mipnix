# Design

## Context

See proposal.md for the motivation. The relevant current state:

- `NotificationRecord.image` holds the `image-path` hint, the `image_path` alias, or an absolute app icon. The parser only keeps absolute paths; a themed icon name stays a name.
- `Notifications.tsx` renders an image only when `image` is absolute and the file exists. Screenshot cards are detected by the `default` and `annotate` action ids and already have Tonen and Bewerken buttons. Every other card is a plain box.
- Screenshot cards fall back to `~/.cache/hyprshot/last` through `screenshotPath`, because older captures may lack an `image-path`.
- `wl-copy` is installed system-wide by the Hyprland desktop module. It accepts text as an argument and file bytes on stdin, and takes `--type` to override the MIME type.

## Goals / Non-Goals

**Goals:**

- One copy row for every card that displays a local image, screenshot or not.
- One-click path copy and one-click image copy, with compact feedback.
- Icon-only screenshot controls without losing their meaning.

**Non-Goals:**

- Notifications that only carry inline `image-data`. mipbar does not display those images today, so there is no visible card to copy from.
- `file://` image URIs. The parser does not treat them as local paths today; changing that is a separate parser concern.
- Copying themed icon names. They are not files.
- Copying multiple images from one notification.

## Decisions

### 1. Resolve one displayed image path per card

**Decision**: Add a pure helper that returns the path the card shows: `screenshotPath(n, fallback)` for a screenshot card, `n.image` otherwise, and only when the result is absolute. The renderer and both copy controls use that one helper, so the copy buttons always refer to the image the user sees.

**Why**: The reveal and annotate controls already use the screenshot fallback. Reusing it keeps all controls on a card pointed at the same file, including older cards whose notification carried no image path.

**Alternative considered**: Use `n.image` everywhere. That breaks screenshot cards that rely on the last-capture marker, which is exactly the case the existing spec covers.

### 2. Copy through `wl-copy`

**Decision**: Copy text with `wl-copy <path>`. Copy an image with:

```sh
sh -c 'exec wl-copy --type "$1" < "$2"' sh "$mime" "$path"
```

The MIME type comes from `Gio.File.query_info("standard::content-type")`, with an extension fallback when Gio returns nothing. Bytes go through unchanged; no re-encoding.

**Why**: `wl-copy` is already present, works with the Wayland session, and preserves the original file. Passing the MIME type is required because stdin gives `wl-copy` no filename to infer from. Positional parameters in `sh -c` avoid quoting a notification-controlled path into a shell string.

**Alternatives considered**:

- *GTK `Gdk.Clipboard` with a `GdkPixbuf` texture*: avoids the subprocess, but decodes and re-encodes the image and makes tests depend on a display.
- *`wl-copy --type image/png` for everything*: simple, but falsely labels JPEG and other formats. Apps that trust the type then receive invalid PNG.
- *ImageMagick conversion to PNG*: adds a conversion step and changes the bytes. Not needed for the common case.

### 3. Per-card feedback without a new notification

**Decision**: The copy button swaps its icon to `object-select-symbolic` for about 1.5 seconds. A missing file swaps to `dialog-warning-symbolic` and sets the tooltip to "Bestand weg" for about 2.5 seconds.

**Why**: A toast would be captured by mipbar and add another card, which is noise. A text label would widen the row the icons were meant to keep small. The checkmark and warning are visible in place.

**Alternative considered**: A shared status label at the bottom of the popover. It is easier to implement but couples unrelated cards and shifts the layout.

### 4. Symbolic icons from the GTK theme

**Decision**: Use `view-reveal-symbolic` for Tonen, `document-edit-symbolic` for Bewerken, `edit-copy-symbolic` for the path, and `image-x-generic-symbolic` for the image. Each button carries the Dutch action name as tooltip and accessible label.

**Why**: mipbar already uses symbolic icons in QuickSettings, Camera and Screenshare. They follow the theme and need no Nerd Font glyph mapping. There is no distinct "copy image" icon in Adwaita; the image icon plus its tooltip is the clearest pairing with the adjacent copy icon.

**Alternative considered**: Nerd Font glyphs in labels, which the bar uses for status icons. They would need tested code points and do not bring an accessible name for free.

### 5. One card layout for both kinds

**Decision**: Build the card as a vertical box. A screenshot card puts its body inside the existing full-width button, then the Tonen and Bewerken row. Any card with a local image then gets a second row with the copy controls. Generic cards keep an unclickable body, so activating them still does nothing.

**Why**: The current two return branches duplicate the body. A single structure makes the copy row apply everywhere and keeps the sender-action rule visible in one place.

## Risks / Trade-offs

- **[Clipboard manager history]** Copying a path or image adds an entry to a clipboard manager. → Expected clipboard behavior; no mitigation needed.
- **[Sensitive images]** Any local app can read the clipboard after a copy. → The user explicitly asks for the copy action; the control is per image.
- **[`wl-copy` not on PATH]** If the bar is started outside the desktop session, the copy fails. → The Hyprland module already installs `wl-clipboard` as a system package, the same way `walker` and the other bar commands are resolved.
- **[File disappears between render and click]** The image was visible when the card rendered. → Check existence again before copying and show the warning state.
- **[Large images]** Reading the file through stdin briefly holds it in the pipeline. → `wl-copy` streams from the file descriptor; no extra copy in mipbar.
- **[Icon theme lacks a name]** A symbolic icon can render as a missing-image glyph. → All four names are standard Adwaita names already available in the session; verify on the desktop during rollout.

## Migration Plan

1. Add the helper and its tests, then the copy controls and icon changes.
2. Rebuild mipbar with `nix build .#mipbar`.
3. Run `rme up_home` on the desktop.
4. Verify a screenshot card and a generic image notification: copy path, copy image, paste into an image-capable app, and delete a file before clicking to see the warning.
5. Rollback is reverting the change; no data or configuration migration is involved.
