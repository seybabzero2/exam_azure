using System;
using System.ComponentModel.DataAnnotations;

namespace Exam_azure
{
    public class PlayerScore
    {
        public int Id { get; set; }

        [Required]
        [StringLength(100)]
        public string PlayerName { get; set; }

        [Required]
        public int Score { get; set; }

        public DateTime GameDate { get; set; } = DateTime.UtcNow;
    }
}
