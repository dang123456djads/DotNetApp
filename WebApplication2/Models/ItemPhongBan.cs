using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace WebApplication2.Models
{
    [Table("PhongBan")] //Tên trùng tên với table trong csdl
    internal class ItemPhongBan
    {
        [Key]
        public int IdPhongBan { get; set; }
        public string TenPhongBan { get; set; }
    }
}
