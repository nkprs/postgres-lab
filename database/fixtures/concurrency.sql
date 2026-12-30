BEGIN;
SET LOCAL lock_timeout='3s';
CREATE TABLE IF NOT EXISTS lab.work(id int PRIMARY KEY,qty int NOT NULL CHECK(qty>=0),
 version int NOT NULL DEFAULT 0,ready boolean NOT NULL DEFAULT true);
TRUNCATE lab.work;
INSERT INTO lab.work(id,qty) VALUES(1,1),(2,1),(3,1);
COMMIT;
