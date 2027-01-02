#Updates the DB from 74 to 75
#Adds a column to the character table for storing exploitable records

ALTER TABLE `characters`
	ADD column `exp_record` LONGTEXT COLLATE 'utf8mb4_unicode_ci' NOT NULL AFTER `gen_record`;
