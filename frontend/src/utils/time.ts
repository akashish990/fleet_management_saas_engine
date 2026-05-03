import dayjs, { Dayjs } from 'dayjs'
import utc from 'dayjs/plugin/utc'
import timezone from 'dayjs/plugin/timezone'
import relativeTime from 'dayjs/plugin/relativeTime'

dayjs.extend(utc)
dayjs.extend(timezone)
dayjs.extend(relativeTime)

/**
 * Format a UTC timestamp for display in the user's timezone.
 * value: ISO string, Date, or any dayjs-parseable value from the API (always UTC)
 * format: dayjs format string e.g. 'DD MMM YYYY, HH:mm:ss'
 * tz: IANA timezone string from user profile e.g. 'Asia/Kolkata'
 */
export function formatTime(
  value: string | Date | null | undefined,
  format: string,
  tz?: string | null
): string {
  if (!value) return '—'
  const zone = tz || 'UTC'
  return dayjs.utc(value).tz(zone).format(format)
}

/**
 * Relative time ("2 hours ago") rendered in the user's timezone.
 */
export function fromNowTz(
  value: string | Date | null | undefined,
  tz?: string | null
): string {
  if (!value) return '—'
  const zone = tz || 'UTC'
  return dayjs.utc(value).tz(zone).fromNow()
}

/**
 * Current time as a Dayjs object in the user's timezone.
 * Used for preset date ranges in TimeRangeSelector.
 */
export function nowTz(tz?: string | null): Dayjs {
  return dayjs().tz(tz || 'UTC')
}

/**
 * Convert a Dayjs value that the user picked (interpreted as being in `tz`)
 * to a UTC string suitable for sending to the backend API.
 * e.g. user in IST picks "2024-01-01 00:00:00" → "2023-12-31 18:30:00" (UTC)
 */
export function toUTCString(value: Dayjs, tz: string): string {
  return dayjs.tz(value.format('YYYY-MM-DD HH:mm:ss'), tz).utc().format('YYYY-MM-DD HH:mm:ss')
}

export { dayjs }
