-- Database name suggestion: robot_arm

-- 1) Table that stores poses
CREATE TABLE IF NOT EXISTS poses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  m1 TINYINT UNSIGNED NOT NULL,
  m2 TINYINT UNSIGNED NOT NULL,
  m3 TINYINT UNSIGNED NOT NULL,
  m4 TINYINT UNSIGNED NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2) Single-row status table (what the microcontroller polls)
CREATE TABLE IF NOT EXISTS controller_status (
  id TINYINT UNSIGNED PRIMARY KEY,
  run TINYINT(1) NOT NULL DEFAULT 0, -- 0=idle, 1=run latest pose
  pose_id INT NULL,                  -- optional: explicit pose to run
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_pose_id FOREIGN KEY (pose_id) REFERENCES poses(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- seed single status row
INSERT INTO controller_status (id, run, pose_id)
VALUES (1, 0, NULL)
ON DUPLICATE KEY UPDATE id = id;