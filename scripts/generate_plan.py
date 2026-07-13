#!/usr/bin/env python3
"""Generate a 365-day canonical (Genesis -> Revelation) Bible reading plan.

Output CSV format:  day,reading
Chapters are grouped contiguously and never span across two books, so every
row is a clean reference such as "Genesis 1-3" or "Revelation 21-22".
The en dash (U+2013) is used to match the requested example formatting.
"""

# (book name, number of chapters) in canonical Protestant order (66 books, 1189 chapters)
BOOKS = [
    ("Genesis", 50), ("Exodus", 40), ("Leviticus", 27), ("Numbers", 36),
    ("Deuteronomy", 34), ("Joshua", 24), ("Judges", 21), ("Ruth", 4),
    ("1 Samuel", 31), ("2 Samuel", 24), ("1 Kings", 22), ("2 Kings", 25),
    ("1 Chronicles", 29), ("2 Chronicles", 36), ("Ezra", 10), ("Nehemiah", 13),
    ("Esther", 10), ("Job", 42), ("Psalms", 150), ("Proverbs", 31),
    ("Ecclesiastes", 12), ("Song of Solomon", 8), ("Isaiah", 66),
    ("Jeremiah", 52), ("Lamentations", 5), ("Ezekiel", 48), ("Daniel", 12),
    ("Hosea", 14), ("Joel", 3), ("Amos", 9), ("Obadiah", 1), ("Jonah", 4),
    ("Micah", 7), ("Nahum", 3), ("Habakkuk", 3), ("Zephaniah", 3),
    ("Haggai", 2), ("Zechariah", 14), ("Malachi", 4), ("Matthew", 28),
    ("Mark", 16), ("Luke", 24), ("John", 21), ("Acts", 28), ("Romans", 16),
    ("1 Corinthians", 16), ("2 Corinthians", 13), ("Galatians", 6),
    ("Ephesians", 6), ("Philippians", 4), ("Colossians", 4),
    ("1 Thessalonians", 5), ("2 Thessalonians", 3), ("1 Timothy", 6),
    ("2 Timothy", 4), ("Titus", 3), ("Philemon", 1), ("Hebrews", 13),
    ("James", 5), ("1 Peter", 5), ("2 Peter", 3), ("1 John", 5),
    ("2 John", 1), ("3 John", 1), ("Jude", 1), ("Revelation", 22),
]

TOTAL_DAYS = 365
DASH = "\u2013"  # en dash


def allocate_days():
    total_chapters = sum(c for _, c in BOOKS)
    # Proportional allocation, at least 1 day per book.
    raw = [(name, chapters, chapters / total_chapters * TOTAL_DAYS)
           for name, chapters in BOOKS]
    days = [max(1, round(r)) for _, _, r in raw]

    # Adjust so the days sum to exactly TOTAL_DAYS, and never exceed a book's
    # chapter count (a day must contain at least one chapter).
    def fix():
        diff = sum(days) - TOTAL_DAYS
        # Remove days from the books that can most afford it (largest days,
        # still > 1) when we have too many.
        while diff > 0:
            idx = max(range(len(days)), key=lambda i: (days[i], BOOKS[i][1]))
            if days[idx] > 1:
                days[idx] -= 1
                diff -= 1
            else:
                break
        # Add days to the books with the most chapters per day when too few.
        while diff < 0:
            candidates = [i for i in range(len(days)) if days[i] < BOOKS[i][1]]
            idx = max(candidates, key=lambda i: BOOKS[i][1] / days[i])
            days[idx] += 1
            diff += 1

    fix()
    assert sum(days) == TOTAL_DAYS, sum(days)
    return days


def split_chapters(num_chapters, num_days):
    """Split `num_chapters` into `num_days` contiguous groups as evenly as possible."""
    base = num_chapters // num_days
    extra = num_chapters % num_days
    groups = []
    start = 1
    for i in range(num_days):
        size = base + (1 if i < extra else 0)
        end = start + size - 1
        groups.append((start, end))
        start = end + 1
    return groups


def main():
    days = allocate_days()
    rows = []
    day_number = 0
    for (name, chapters), num_days in zip(BOOKS, days):
        for start, end in split_chapters(chapters, num_days):
            day_number += 1
            if start == end:
                reading = f"{name} {start}"
            else:
                reading = f"{name} {start}{DASH}{end}"
            rows.append((day_number, reading))

    assert day_number == TOTAL_DAYS, day_number

    lines = ["day,reading"]
    for day, reading in rows:
        lines.append(f"{day},{reading}")
    with open("BibleChallenge/Resources/bible-plan.csv", "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"Wrote {day_number} days.")
    print("First:", rows[0])
    print("Last:", rows[-1])


if __name__ == "__main__":
    main()
