import { describe, expect, it } from 'vitest';
import { wallTimeInstants } from './wall-time';
import { getTodayRangeUtc } from './analytics';

const zone = 'Australia/Lord_Howe';

describe('half-hour DST transitions', () => {
  it.each([
    ['2026-10-04', '01:59', ['2026-10-03T15:29:00Z']],
    ['2026-10-04', '02:00', []],
    ['2026-10-04', '02:29', []],
    ['2026-10-04', '02:30', ['2026-10-03T15:30:00Z']],
    ['2026-04-05', '01:29', ['2026-04-04T14:29:00Z']],
    ['2026-04-05', '01:30', ['2026-04-04T14:30:00Z', '2026-04-04T15:00:00Z']],
    ['2026-04-05', '01:59', ['2026-04-04T14:59:00Z', '2026-04-04T15:29:00Z']],
    ['2026-04-05', '02:00', ['2026-04-04T15:30:00Z']],
  ])('resolves %s %s at the gap/fold boundaries', (day, time, expected) => {
    expect(wallTimeInstants(day, time, zone)).toEqual(expected.map(value => Date.parse(value)));
  });

  it.each([
    ['2026-10-03T15:30:00Z', '2026-10-03T13:30:00Z', '2026-10-04T13:00:00Z', 23.5],
    ['2026-04-04T15:00:00Z', '2026-04-04T13:00:00Z', '2026-04-05T13:30:00Z', 24.5],
  ])('keeps the analytics day stable across %s', (transition, start, end, hours) => {
    // Check both sides of the clock change, including the exact transition.
    for (const delta of [-1, 0, 1]) {
      const range = getTodayRangeUtc(new Date(Date.parse(transition) + delta), zone);
      expect(range.startUtc.toISOString()).toBe(new Date(start).toISOString());
      expect(range.endUtc.toISOString()).toBe(new Date(end).toISOString());
      expect(range.endUtc.getTime() - range.startUtc.getTime()).toBe(hours * 3_600_000);
    }
  });
});
