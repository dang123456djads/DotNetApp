# DotNetApp

Bài tập lớn môn Lập trình .NET – đề tài **Quản lý khách sạn**. Nhóm: Đăng (nhóm trưởng), Nguyên, Khánh.

## Nội dung hiện tại

- `WebApplication2/`: **project mẫu của thầy** (ASP.NET Core MVC, .NET 9, Entity Framework Core 9.0.23). Dùng để tham khảo cách kết nối dữ liệu:
  - `Models/ItemPhongBan.cs`: lớp `Item…` gắn `[Table("PhongBan")]`, `[Key]`.
  - `Models/MyDbContext.cs`: `DbSet<ItemPhongBan>`, chuỗi kết nối trong `OnConfiguring`.
  - `Controllers/HomeController.cs` → `Lab6()`: `db.PhongBan.ToList()` rồi hiển thị ra View.

Project WinForms của nhóm sẽ được dựng từ đầu theo hướng dẫn trong tài liệu nhóm (Giai đoạn 0).

## Mở project mẫu

1. Visual Studio → **File → Open → Project/Solution** → `WebApplication2/WebApplication2.sln` (không dùng *Open Folder*).
2. Lab6 đọc CSDL `Company`, bảng `PhongBan`: sửa `Data Source=GV709` trong `Models/MyDbContext.cs` thành SQL Server trên máy mình.
3. Project nhắm .NET 9. Máy chỉ có .NET 10 (Visual Studio 2026) thì cài thêm ASP.NET Core Runtime 9, hoặc đổi `<TargetFramework>` trong `WebApplication2.csproj` thành `net10.0` để chạy thử.
