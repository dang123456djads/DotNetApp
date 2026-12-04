using Microsoft.EntityFrameworkCore;

namespace WebApplication2.Models
{
    internal class MyDbContext : DbContext
    {
        //Khai báo các bảng trong csdl
        public DbSet<ItemPhongBan> PhongBan { get; set; }
        protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        {
            optionsBuilder.UseSqlServer("Data Source=GV709;Initial Catalog=Company; Integrated Security=True; TrustServerCertificate=true;");
        }
    }
}
