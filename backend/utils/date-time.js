const SUPPORTED_TIMEZONES = new Set([
  "UTC",
  "GMT",
  ...(typeof Intl.supportedValuesOf === "function"
    ? Intl.supportedValuesOf("timeZone")
    : []),
]);

function assertValidLocalDate(date, fieldName = "localDate") {
  if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    throw new Error(`Format ${fieldName} harus YYYY-MM-DD`);
  }

  const parsed = new Date(`${date}T00:00:00.000Z`);
  if (
    Number.isNaN(parsed.getTime()) ||
    parsed.toISOString().slice(0, 10) !== date
  ) {
    throw new Error(`Tanggal ${fieldName} tidak valid`);
  }
}

function assertValidTimezoneId(timezoneId) {
  if (typeof timezoneId !== "string" || !timezoneId.trim()) {
    throw new Error("Format timezoneId tidak valid");
  }

  const tz = timezoneId.trim();
  if (SUPPORTED_TIMEZONES.has(tz)) {
    return;
  }

  try {
    Intl.DateTimeFormat(undefined, { timeZone: tz });
  } catch {
    throw new Error("timezoneId bukan zona waktu IANA yang valid");
  }
}

module.exports = {
  assertValidLocalDate,
  assertValidTimezoneId,
};
