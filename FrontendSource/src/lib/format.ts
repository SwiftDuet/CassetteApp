/** A length in bytes for people: `912 bytes`, `14.2 KB`, `3.1 MB`, in powers of 1000 as the Finder counts. */
export function bytes(length: number): string {
  if (length < 1000) return `${length} ${length === 1 ? "byte" : "bytes"}`
  const units = ["KB", "MB", "GB", "TB"]
  let value = length / 1000
  let unit = 0
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000
    unit += 1
  }
  return `${value.toFixed(value < 10 ? 1 : 0)} ${units[unit]}`
}

/** A whole number with separators: `12,345`. */
export function count(value: number): string {
  return value.toLocaleString("en")
}

/** What `stored` saves of `length`, as a percentage: `62%`, or `0%` if nothing. */
export function saving(length: number, stored: number): number {
  return length === 0 ? 0 : Math.max(0, Math.round((1 - stored / length) * 100))
}

/** The last component of a path. */
export function fileName(path: string): string {
  return path.slice(path.lastIndexOf("/") + 1)
}

/** The directory of a path, without its last component, or an empty string at the top. */
export function folder(path: string): string {
  const slash = path.lastIndexOf("/")
  return slash < 0 ? "" : path.slice(0, slash)
}

/** The kinds of file that the list tells apart, each with its colour. */
export type Kind = "markup" | "script" | "style" | "data" | "image" | "font" | "media" | "text" | "other"

export const kinds: { readonly [K in Kind]: { readonly label: string; readonly hue: number } } = {
  markup: { label: "Markup", hue: 18 },
  script: { label: "Script", hue: 48 },
  style: { label: "Style", hue: 205 },
  data: { label: "Data", hue: 160 },
  image: { label: "Image", hue: 290 },
  font: { label: "Font", hue: 330 },
  media: { label: "Media", hue: 250 },
  text: { label: "Text", hue: 95 },
  other: { label: "File", hue: 220 },
}

/** The kind of a file of `mimeType`. */
export function kindOf(mimeType: string): Kind {
  const type = mimeType.split(";")[0].trim().toLowerCase()
  if (type === "text/html" || type === "application/xhtml+xml" || type.endsWith("xml")) return "markup"
  if (type.includes("javascript") || type === "application/wasm") return "script"
  if (type === "text/css") return "style"
  if (type.includes("json") || type === "text/csv") return "data"
  if (type.startsWith("image/")) return "image"
  if (type.startsWith("font/") || type.includes("fontobject")) return "font"
  if (type.startsWith("audio/") || type.startsWith("video/")) return "media"
  if (type.startsWith("text/")) return "text"
  return "other"
}

/** The short label of a file's badge: its extension, such as `JS`, or its kind's first letters. */
export function badge(path: string, kind: Kind): string {
  const name = fileName(path)
  const dot = name.lastIndexOf(".")
  const extension = dot > 0 ? name.slice(dot + 1) : ""
  return (extension && extension.length <= 4 ? extension : kinds[kind].label.slice(0, 3)).toUpperCase()
}

/** A keyboard shortcut as the platform writes it: `⌘O` on macOS, `Ctrl+O` elsewhere. */
export function shortcut(key: string): string {
  return /Mac/.test(navigator.platform) ? `⌘${key}` : `Ctrl+${key}`
}
