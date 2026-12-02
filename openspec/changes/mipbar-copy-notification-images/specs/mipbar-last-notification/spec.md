# Spec Delta

## MODIFIED Requirements

### Requirement: read-only-for-other-applications

A notification from an application other than the screenshot tool SHALL NOT be
presented with controls that invoke the sender's actions. Activating its card
SHALL NOT run anything. Copy controls are local bar behavior and SHALL be
allowed.

Actions in a notification are identifiers understood by the application that
sent it. The bar cannot execute them on that application's behalf.

#### Scenario: generic notification

- **WHEN** a notification from a chat client or a build tool is shown in the list
- **THEN** its card SHALL show its text and image
- **AND** it SHALL offer the copy controls when it displays a local image
- **AND** it SHALL NOT show buttons for the sender's actions

#### Scenario: activate a generic card

- **WHEN** the user clicks the card of a generic notification
- **THEN** nothing SHALL be launched and the popover SHALL stay usable

## ADDED Requirements

### Requirement: copy-an-image-path

Every notification card that displays a local image SHALL offer a control that
copies the image's absolute path to the clipboard as text. A screenshot card
without an image path SHALL copy the recorded capture path. A file that no
longer exists SHALL be reported instead of copied.

#### Scenario: copy the path of a screenshot

- **WHEN** the user activates the path control on a screenshot card
- **THEN** the clipboard SHALL contain the absolute path of that screenshot

#### Scenario: copy the path of another application's image

- **WHEN** the user activates the path control on a notification from another application
- **THEN** the clipboard SHALL contain the absolute path of that notification's image

#### Scenario: screenshot without an image path

- **WHEN** a screenshot card has no image path and the user activates the path control
- **THEN** the clipboard SHALL contain the recorded capture path

#### Scenario: image file is gone

- **WHEN** the image no longer exists and the user activates the path control
- **THEN** the card SHALL report that the file is gone
- **AND** the clipboard SHALL NOT be changed

#### Scenario: no local image

- **WHEN** a card shows a themed icon or only inline image data
- **THEN** it SHALL NOT offer copy controls

### Requirement: copy-an-image

Every notification card that displays a local image SHALL offer a control that
copies the image file to the clipboard with the file's MIME type. The bytes SHALL
be copied unchanged. A file that no longer exists SHALL be reported and SHALL
NOT be written to the clipboard.

#### Scenario: copy a PNG screenshot

- **WHEN** the user activates the image control on a PNG screenshot card
- **THEN** the clipboard SHALL offer the file's bytes as `image/png`

#### Scenario: copy a JPEG from another application

- **WHEN** the user activates the image control on a JPEG notification image
- **THEN** the clipboard SHALL offer the file's bytes as `image/jpeg`

#### Scenario: image file is gone

- **WHEN** the image no longer exists and the user activates the image control
- **THEN** the card SHALL report that the file is gone
- **AND** the clipboard SHALL NOT be changed

#### Scenario: copy confirmation

- **WHEN** a copy completes
- **THEN** the control SHALL briefly confirm that the content was copied

### Requirement: compact-notification-controls

The Tonen and Bewerken controls on a screenshot card SHALL be icon-only buttons.
Each SHALL expose its Dutch action name as accessible text and as a tooltip. The
copy controls SHALL sit on a separate row from Tonen and Bewerken.

#### Scenario: screenshot controls

- **WHEN** a screenshot card is shown
- **THEN** Tonen SHALL render as a view icon without visible text
- **AND** Bewerken SHALL render as a pencil icon without visible text
- **AND** both SHALL have the action name as tooltip and accessible text

#### Scenario: copy row

- **WHEN** a card displays an image
- **THEN** its copy controls SHALL render on a row below the Tonen and Bewerken row
- **AND** the card SHALL stay within the popover width
