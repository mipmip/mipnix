import { execAsync } from "ags/process"

export const hyprEval = (code: string) => execAsync(["hyprctl", "eval", code])

export const hyprDispatch = (...dispatchers: string[]) =>
  hyprEval(dispatchers.map((d) => `hl.dispatch(${d})`).join(" "))

export const focusWindow = (selector: string) =>
  `hl.dsp.focus({ window = "${selector}" })`

export const focusWorkspace = (id: number) => `hl.dsp.focus({ workspace = ${id} })`

export const moveWindowToWorkspace = (selector: string, id: number) =>
  `hl.dsp.window.move({ workspace = ${id}, window = "${selector}" })`

export const moveWorkspaceToMonitor = (id: number, monitor: string) =>
  `hl.dsp.workspace.move({ workspace = ${id}, monitor = "${monitor}" })`
