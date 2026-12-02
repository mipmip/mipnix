# Proposal

## Why

mipbar shows the image from a notification, but getting that image out again means finding the file by hand. A screenshot can be reopened in the file manager, yet neither its path nor the image itself can be put on the clipboard from the notification card. The same gap applies to every other application that sends an image.

## What Changes

- Every notification card that shows an image gains two icon buttons: one copies the absolute path, the other copies the image file.
- The existing screenshot controls become icon-only: an eye for Tonen and a pencil for Bewerken. The two copy controls sit on a second row, so the 320px popover stays readable.
- A click confirms with a short "Gekopieerd" label; a file that disappeared reports "Bestand weg".
- Copying uses `wl-copy`, which the desktop already installs. The image keeps its detected MIME type, so PNG screenshots stay PNG and JPEG stays JPEG.
- Generic notifications keep their rule that sender actions are never invoked. Copy controls are local and are explicitly allowed.
- Notifications that carry only inline `image-data` are out of scope, because mipbar does not display those images today.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `mipbar-last-notification`: image cards gain copy-path and copy-image controls, screenshot controls become icon-only, and generic cards may carry copy controls without invoking sender actions.

## Impact

- `packages/mipbar/widget/Notifications.tsx`: icon controls, copy row and feedback.
- `packages/mipbar/state/notification.ts` and its tests: resolve the displayed image path and its MIME type.
- `packages/mipbar/style.scss`: compact icon buttons and the copy row.
- No new dependency: `wl-clipboard` is already installed by the Hyprland desktop module.
- Rollout: `rme up_home`, then copy from a screenshot card and from a generic image notification.
