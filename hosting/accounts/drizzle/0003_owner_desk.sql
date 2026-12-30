CREATE TABLE `toon_owner_desk` (
	`kind` text NOT NULL,
	`at` integer NOT NULL,
	`user_id` text NOT NULL,
	`created_at` integer NOT NULL,
	PRIMARY KEY(`kind`, `at`)
);
