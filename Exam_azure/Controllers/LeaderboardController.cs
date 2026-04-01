using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.ApplicationInsights;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Exam_azure.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class LeaderboardController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly TelemetryClient _telemetryClient;

        public LeaderboardController(AppDbContext context, TelemetryClient telemetryClient)
        {
            _context = context;
            _telemetryClient = telemetryClient;
        }
        [HttpPost]
        public async Task<ActionResult<PlayerScore>> PostPlayerScore(PlayerScore playerScore)
        {
            if (playerScore.GameDate == default)
            {
                playerScore.GameDate = DateTime.UtcNow;
            }

            _context.PlayerScores.Add(playerScore);
            await _context.SaveChangesAsync();

            if (playerScore.Score > 1000)
            {
                _telemetryClient.TrackEvent("HighscoreAchieved", new Dictionary<string, string>
                {
                    { "PlayerName", playerScore.PlayerName },
                    { "Score", playerScore.Score.ToString() }
                });
            }

            return CreatedAtAction(nameof(GetTop10), new { id = playerScore.Id }, playerScore);
        }
        [HttpGet("top10")]
        public async Task<ActionResult<IEnumerable<PlayerScore>>> GetTop10()
        {
            return await _context.PlayerScores
                .OrderByDescending(ps => ps.Score)
                .Take(10)
                .ToListAsync();
        }
    }
}
