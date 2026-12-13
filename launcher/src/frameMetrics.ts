import type { LiveTelemetry } from './types'

// The interval distribution spans the full reporting window. The FPS line
// immediately after it covers only the most recent one-second sample.
export function updateFrameMetrics(stats: LiveTelemetry, text: string): boolean {
  const report = text.match(/\btimes between presents over (\d+) frames:.*\btotal interval (\d+) us\b/)
  if (report) {
    const frames = Number(report[1])
    const us = Number(report[2])
    if (!Number.isSafeInteger(frames) || !Number.isSafeInteger(us) || frames <= 0 || us <= 0) return false
    stats.fps = frames * 1e6 / us
    stats.frameMs = us / (frames * 1000)
    // Match the frame distribution, never the following frame-to-frame deltas.
    const tail = report[0].split(';', 1)[0].match(/\b99th (\d+(?:\.\d+)?), longest\b/)
    const p99 = Number(tail?.[1])
    if (Number.isFinite(p99) && p99 > 0) stats.p99Ms = p99
    else delete stats.p99Ms
    stats.hasIntervalTotal = true
    return true
  }

  // Older runtimes only have the paired FPS and frame-time line. Avoid
  // mixing that sample with a full window or with unrelated FPS mentions.
  if (stats.hasIntervalTotal) return false
  const sample = text.match(/\b(\d+(?:\.\d+)?)\s*fps,?\s+(\d+(?:\.\d+)?)\s*ms\/frame\b/i)
  if (!sample) return false
  const fps = Number(sample[1])
  const ms = Number(sample[2])
  if (!Number.isFinite(fps) || !Number.isFinite(ms)) return false
  stats.fps = fps
  stats.frameMs = ms
  return true
}
