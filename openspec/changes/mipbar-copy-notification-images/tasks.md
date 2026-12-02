# Tasks

## 1. Displayed image path

- [x] 1.1 Add a pure helper to `state/notification.ts` that returns the path a card displays: the screenshot fallback for screenshot cards, `n.image` otherwise, and only when the result is absolute; verify with unit tests in `state/notification.test.ts`
- [x] 1.2 Cover a screenshot with an image path, a screenshot that needs the last-capture fallback, a generic notification, a themed icon name, an inline `image-data` notification, and a relative path; verify `nix build .#checks.x86_64-linux.mipbar-last-notification` passes

## 2. Card controls

- [x] 2.1 Replace the two card branches in `widget/Notifications.tsx` with one vertical card layout that keeps the screenshot body clickable and the generic body inert; verify a generic card still launches nothing when clicked
- [x] 2.2 Replace the Tonen and Bewerken labels with `view-reveal-symbolic` and `document-edit-symbolic` images; verify each button has the Dutch name as tooltip and accessible label
- [x] 2.3 Add the copy row for every card with a displayed path, using `edit-copy-symbolic` for the path and `image-x-generic-symbolic` for the image, both with Dutch tooltips and accessible labels; verify a screenshot card shows two rows and a generic image card shows the copy row

## 3. Clipboard behavior

- [x] 3.1 Copy the displayed path through `wl-copy <path>`; verify a screenshot and a generic notification both put their own absolute path on the clipboard
- [x] 3.2 Copy the image through `sh -c 'exec wl-copy --type "$1" < "$2"' sh "$mime" "$path"`, with the MIME type from Gio and an extension fallback; verify `wl-paste --list-types` reports `image/png` for a screenshot and `image/jpeg` for a JPEG image
- [x] 3.3 Check the file again before each copy and show the warning state with tooltip "Bestand weg" when it is gone; verify by deleting a notification image and activating both controls
- [x] 3.4 Swap the clicked control to `object-select-symbolic` for about 1.5 seconds after success; verify the icon returns without adding a notification card

## 4. Style and integration

- [x] 4.1 Style the two control rows and icon buttons in `style.scss` so the copy row sits below the screenshot row and stays inside the 320px popover; verify on the desktop that four controls fit without clipping
- [x] 4.2 Build mipbar with `nix build .#mipbar`; verify the build succeeds
- [ ] 4.3 Run `rme up_home` on the desktop and verify path and image copy from a screenshot card, image copy from a generic PNG or JPEG notification, the warning state, and the icon-only Tonen and Bewerken controls
- [x] 4.4 Run `openspec validate mipbar-copy-notification-images --strict`; verify the change passes

## Workflow follow-up

- Archive the change after the desktop verification completes.
