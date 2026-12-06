## Làm gì
- 

## Cách kiểm tra
1. Chạy lại Database/QuanLyKhachSan.sql (nếu có đổi)
2. Đăng nhập admin / 123456
3. ...

## Ảnh chụp màn hình

## Checklist
- [ ] Build không lỗi, không cảnh báo mới
- [ ] Form không gọi MyDbContext trực tiếp
- [ ] Mọi sự kiện có try/catch → ThongBao.XuLyLoi
- [ ] Đã thử dữ liệu rỗng / sai định dạng / trùng / xóa dữ liệu đang được tham chiếu
- [ ] Không sửa file của người khác (MyDbContext.cs, FormMain.* chỉ Đăng sửa)
