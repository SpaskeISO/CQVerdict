CREATE TABLE IF NOT EXISTS "contest" (
	"id"	INTEGER NOT NULL,
	"name"	TEXT NOT NULL DEFAULT '' CHECK(length(name) <= 200),
	"start_dt"	TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),
	"end_dt"	TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', '3000-01-01')),
	"cross_log_time_tolerance"	TEXT NOT NULL DEFAULT '0s',
	"min_cross_log_mention_percent"	REAL NOT NULL DEFAULT 0 CHECK(min_cross_log_mention_percent >= 0 AND min_cross_log_mention_percent <= 100),
	"min_cross_log_mention_cnt"	INTEGER NOT NULL DEFAULT 0 CHECK(min_cross_log_mention_cnt >= 0),
	"comment"	TEXT CHECK(length(comment) <= 500),
	PRIMARY KEY("id" AUTOINCREMENT)
) STRICT;

CREATE TABLE IF NOT EXISTS "participant" (
	"id"	INTEGER NOT NULL,
	"contest_id"	INTEGER NOT NULL,
	"name"	TEXT NOT NULL DEFAULT '' CHECK(length("name") <= 200),
	"call_sign"	TEXT NOT NULL DEFAULT '' CHECK(length("call_sign") <= 20) COLLATE NOCASE,
	"log_file_path"	TEXT NOT NULL DEFAULT '',
	"status"	TEXT NOT NULL DEFAULT 'pending' CHECK("status" IN ('pending', 'accepted', 'rejected')),
	"rejection_reason"	TEXT,
	"email"	TEXT,
	"phone_number"	TEXT,
	"total_points"	INTEGER NOT NULL DEFAULT 0,
	"last_scored_at"	TEXT,
	UNIQUE("contest_id","call_sign"),
	PRIMARY KEY("id" AUTOINCREMENT),
	CONSTRAINT "fk_participant_contest_id_contest" FOREIGN KEY("contest_id") REFERENCES "contest"("id") ON DELETE CASCADE
) STRICT;

CREATE TABLE IF NOT EXISTS "log_entry" (
	"id"	INTEGER NOT NULL,
	"contest_id"	INTEGER NOT NULL DEFAULT 0,
	"participant_id"	INTEGER NOT NULL DEFAULT 0,
	"source_line"	INTEGER NOT NULL DEFAULT 0,
	"entry_dt"	TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', '1000-01-01')),
	"worked_call"	TEXT NOT NULL DEFAULT '' COLLATE NOCASE,
	"mode_code"	TEXT NOT NULL DEFAULT '',
	"rst_sent"	TEXT NOT NULL DEFAULT '',
	"snr_sent"	TEXT NOT NULL DEFAULT '',
	"rst_rcvd"	TEXT NOT NULL DEFAULT '',
	"snr_rcvd"	TEXT NOT NULL DEFAULT '',
	"wwl_rcvd"	TEXT NOT NULL DEFAULT '',
	"status"	TEXT NOT NULL DEFAULT 'accepted' CHECK("status" IN ('accepted', 'rejected', 'quarantine')),
	"insert_dt"	TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("contest_id") REFERENCES "contest"("id") ON DELETE CASCADE,
	FOREIGN KEY("participant_id") REFERENCES "participant"("id")
) STRICT;

CREATE INDEX IF NOT EXISTS "idx_log_entry_contest_participant" ON "log_entry" (
	"contest_id",
	"participant_id"
);

CREATE INDEX IF NOT EXISTS "idx_log_entry_worked_call" ON "log_entry" (
	"contest_id",
	"worked_call"
);

CREATE INDEX IF NOT EXISTS "idx_log_entry_dt" ON "log_entry" (
	"contest_id",
	"entry_dt"
);
