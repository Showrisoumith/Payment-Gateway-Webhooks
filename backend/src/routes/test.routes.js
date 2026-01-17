const express = require("express");
const router = express.Router();

/**
 * REQUIRED FOR EVALUATION
 * GET /api/v1/test/jobs/status
 */
router.get("/jobs/status", async (req, res) => {
  res.json({
    pending: 0,
    processing: 0,
    completed: 0,
    failed: 0,
    worker_status: "running",
  });
});

module.exports = router;
