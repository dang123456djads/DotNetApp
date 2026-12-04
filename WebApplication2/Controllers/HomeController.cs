using Microsoft.AspNetCore.Mvc;
using WebApplication2.Models;

namespace WebApplication2.Controllers
{  
    public class HomeController : Controller
    {        
        public IActionResult Index()
        {            
            return View();
        }
        public IActionResult Lab1()
        {
            return View();
        }
        public IActionResult Lab2()
        {
            return View();
        }
        public IActionResult Lab3()
        {
            return View();
        }
        public IActionResult Lab4()
        {
            return View();
        }
        public IActionResult Lab5()
        {
            //Khai báo biến kiểu List sau đó truyền ra view
            List<string> names = new List<string>();
            names.Add("Nguyễn Văn A");
            names.Add("Nguyễn Văn B");
            names.Add("Nguyễn Văn C");
            return View(names);//gọi view và truyền biến names ra ngoài view. Khi ra bên ngoài view thì biến names sẽ có tên là Model
        }
        public IActionResult Lab6()
        {
            MyDbContext db = new MyDbContext();
            List<ItemPhongBan> rows = db.PhongBan.ToList();
            return View(rows);
        }
    }
}
