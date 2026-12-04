"""Demo history for the Store screenshots: invented dictations, never anyone's real history.
Same table and columns Yap writes (dictations: id, text, created_at ms, status, word_count)."""
import os, sqlite3, time
path = os.path.expanduser("~/Library/Application Support/Yap/dictation-history/history.sqlite")
os.makedirs(os.path.dirname(path), exist_ok=True)
now = int(time.time() * 1000)
rows = [
    ("Thanks for sending the draft over. The numbers look right to me, so let's lock the budget on Thursday and share it with the team on Friday morning.", 4, "inserted"),
    ("Refactor the upload handler so it streams the file in chunks instead of reading it all into memory, and add a test for files larger than one gigabyte.", 11, "sent"),
    ("Running ten minutes late, start without me and I'll catch up on the notes.", 26, "inserted"),
    ("Meeting notes: the pilot starts on the fifteenth, Sam owns onboarding, and we review the first results two weeks later.", 48, "inserted"),
    ("Can you check why the build fails on the Intel runner? The error starts after the dependency install step.", 95, "sent"),
    ("Remind the landlord that the heating in the back room still turns off at night.", 180, "kept"),
    ("Happy birthday! Hope the trip to Lisbon is everything you wanted it to be.", 420, "inserted"),
    ("Invoice 1042 is paid in full. I attached the receipt, so you can close the ticket.", 900, "copied"),
    ("Write a short summary of this pull request for the changelog, in plain words a customer would understand.", 1500, "sent"),
    ("Groceries: oat milk, two lemons, basil, coffee beans and something for dinner on Sunday.", 2900, "saved"),
    ("I loved the second chapter. The pacing is much better now, and the ending of the scene at the station really lands.", 4300, "inserted"),
    ("Book the room on the fourth floor for the quarterly review and send everyone the agenda the day before.", 7200, "inserted"),
]
db = sqlite3.connect(path)
db.execute("CREATE TABLE IF NOT EXISTS dictations (id INTEGER PRIMARY KEY, text TEXT, created_at INTEGER, status TEXT, word_count INTEGER)")
db.execute("DELETE FROM dictations")
for i, (text, minutes_ago, status) in enumerate(rows, 1):
    db.execute("INSERT INTO dictations VALUES (?,?,?,?,?)", (i, text, now - minutes_ago * 60000, status, len(text.split())))
db.commit(); print(path, len(rows))
