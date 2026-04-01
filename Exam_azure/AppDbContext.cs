using Microsoft.EntityFrameworkCore;

namespace Exam_azure
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
        {
        }

        public DbSet<PlayerScore> PlayerScores { get; set; }
    }
}
