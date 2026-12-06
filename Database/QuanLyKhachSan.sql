/* =====================================================================
   CSDL: QUẢN LÝ KHÁCH SẠN  -  Bài tập lớn Lập trình .NET
   Chạy toàn bộ file này trong SSMS (F5). Script sẽ XÓA và TẠO LẠI CSDL.
   Tài khoản mẫu (mật khẩu đều là 123456): admin, letan1, letan2, ketoan
   ---------------------------------------------------------------------
   Tác giả:
     Đăng  : NhanVien, LoaiPhong, Phong, KhachHang, DichVu (cấu trúc + danh mục)
     Khánh : vùng dữ liệu 12 tháng (cuối file)
   ===================================================================== */
USE master;
GO
IF DB_ID('QuanLyKhachSan') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLyKhachSan SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyKhachSan;
END
GO
CREATE DATABASE QuanLyKhachSan;
GO
USE QuanLyKhachSan;
GO

/* ============================ TẠO BẢNG ============================ */

-- [Đăng] Nhân viên / tài khoản đăng nhập
CREATE TABLE NhanVien (
    MaNV        INT IDENTITY(1,1) CONSTRAINT PK_NhanVien PRIMARY KEY,
    HoTen       NVARCHAR(100) NOT NULL,
    TenDangNhap VARCHAR(50)   NOT NULL CONSTRAINT UQ_NhanVien_TenDangNhap UNIQUE,
    MatKhauHash VARCHAR(64)   NOT NULL,              -- SHA-256 dạng HEX
    VaiTro      VARCHAR(20)   NOT NULL CONSTRAINT CK_NhanVien_VaiTro CHECK (VaiTro IN ('Admin', 'LeTan', 'KeToan')),
    SDT         VARCHAR(15)   NULL,
    TrangThai   BIT           NOT NULL CONSTRAINT DF_NhanVien_TrangThai DEFAULT 1   -- 1: đang làm, 0: đã khóa
);

-- [Nguyên] Loại phòng
CREATE TABLE LoaiPhong (
    MaLoaiPhong  INT IDENTITY(1,1) CONSTRAINT PK_LoaiPhong PRIMARY KEY,
    TenLoai      NVARCHAR(50)  NOT NULL CONSTRAINT UQ_LoaiPhong_TenLoai UNIQUE,
    GiaTheoDem   DECIMAL(18,0) NOT NULL CONSTRAINT CK_LoaiPhong_Gia CHECK (GiaTheoDem > 0),
    SoNguoiToiDa INT           NOT NULL CONSTRAINT CK_LoaiPhong_SoNguoi CHECK (SoNguoiToiDa BETWEEN 1 AND 10),
    MoTa         NVARCHAR(255) NULL
);

-- [Nguyên] Phòng (dữ liệu chính)
CREATE TABLE Phong (
    MaPhong     INT IDENTITY(1,1) CONSTRAINT PK_Phong PRIMARY KEY,
    SoPhong     VARCHAR(10)   NOT NULL CONSTRAINT UQ_Phong_SoPhong UNIQUE,
    Tang        INT           NOT NULL CONSTRAINT CK_Phong_Tang CHECK (Tang BETWEEN 1 AND 50),
    MaLoaiPhong INT           NOT NULL CONSTRAINT FK_Phong_LoaiPhong REFERENCES LoaiPhong(MaLoaiPhong),
    TrangThai   VARCHAR(20)   NOT NULL CONSTRAINT DF_Phong_TrangThai DEFAULT 'Trong'
                CONSTRAINT CK_Phong_TrangThai CHECK (TrangThai IN ('Trong', 'DangO', 'DonDep', 'BaoTri')),
    GhiChu      NVARCHAR(255) NULL
);

-- [Khánh] Khách hàng
CREATE TABLE KhachHang (
    MaKH     INT IDENTITY(1,1) CONSTRAINT PK_KhachHang PRIMARY KEY,
    HoTen    NVARCHAR(100) NOT NULL,
    CCCD     VARCHAR(12)   NOT NULL CONSTRAINT UQ_KhachHang_CCCD UNIQUE,   -- CCCD (VN) hoặc số hộ chiếu
    SDT      VARCHAR(15)   NOT NULL,
    Email    VARCHAR(100)  NULL,
    NgaySinh DATE          NULL,
    GioiTinh NVARCHAR(5)   NULL CONSTRAINT CK_KhachHang_GioiTinh CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    QuocTich NVARCHAR(50)  NOT NULL CONSTRAINT DF_KhachHang_QuocTich DEFAULT N'Việt Nam'
);

-- [Khánh] Phiếu đặt phòng (nghiệp vụ chính)
CREATE TABLE DatPhong (
    MaDatPhong     INT IDENTITY(1,1) CONSTRAINT PK_DatPhong PRIMARY KEY,
    MaKH           INT           NOT NULL CONSTRAINT FK_DatPhong_KhachHang REFERENCES KhachHang(MaKH),
    MaNV           INT           NOT NULL CONSTRAINT FK_DatPhong_NhanVien  REFERENCES NhanVien(MaNV),
    NgayDat        DATETIME      NOT NULL CONSTRAINT DF_DatPhong_NgayDat DEFAULT GETDATE(),
    NgayNhanDuKien DATE          NOT NULL,
    NgayTraDuKien  DATE          NOT NULL,
    TienCoc        DECIMAL(18,0) NOT NULL CONSTRAINT DF_DatPhong_TienCoc DEFAULT 0 CONSTRAINT CK_DatPhong_TienCoc CHECK (TienCoc >= 0),
    TrangThai      VARCHAR(20)   NOT NULL CONSTRAINT DF_DatPhong_TrangThai DEFAULT 'DaDat'
                   CONSTRAINT CK_DatPhong_TrangThai CHECK (TrangThai IN ('DaDat', 'DaNhan', 'DaTra', 'DaHuy')),
    GhiChu         NVARCHAR(255) NULL,
    CONSTRAINT CK_DatPhong_Ngay CHECK (NgayTraDuKien > NgayNhanDuKien)
);

-- [Khánh] Chi tiết đặt phòng: 1 phiếu có thể đặt nhiều phòng
CREATE TABLE ChiTietDatPhong (
    MaCTDP         INT IDENTITY(1,1) CONSTRAINT PK_ChiTietDatPhong PRIMARY KEY,
    MaDatPhong     INT           NOT NULL CONSTRAINT FK_CTDP_DatPhong REFERENCES DatPhong(MaDatPhong),
    MaPhong        INT           NOT NULL CONSTRAINT FK_CTDP_Phong    REFERENCES Phong(MaPhong),
    DonGia         DECIMAL(18,0) NOT NULL CONSTRAINT CK_CTDP_DonGia CHECK (DonGia > 0),   -- giá tại thời điểm đặt
    NgayNhanThucTe DATETIME      NULL,
    NgayTraThucTe  DATETIME      NULL,
    CONSTRAINT UQ_CTDP_DatPhong_Phong UNIQUE (MaDatPhong, MaPhong)
);

-- [Đăng] Dịch vụ
CREATE TABLE DichVu (
    MaDV      INT IDENTITY(1,1) CONSTRAINT PK_DichVu PRIMARY KEY,
    TenDV     NVARCHAR(100) NOT NULL CONSTRAINT UQ_DichVu_TenDV UNIQUE,
    DonViTinh NVARCHAR(20)  NOT NULL,
    DonGia    DECIMAL(18,0) NOT NULL CONSTRAINT CK_DichVu_DonGia CHECK (DonGia >= 0),
    TrangThai BIT           NOT NULL CONSTRAINT DF_DichVu_TrangThai DEFAULT 1   -- 1: đang kinh doanh
);

-- [Đăng] Khách sử dụng dịch vụ trong thời gian ở
CREATE TABLE SuDungDichVu (
    MaSDDV     INT IDENTITY(1,1) CONSTRAINT PK_SuDungDichVu PRIMARY KEY,
    MaCTDP     INT           NOT NULL CONSTRAINT FK_SDDV_CTDP   REFERENCES ChiTietDatPhong(MaCTDP),
    MaDV       INT           NOT NULL CONSTRAINT FK_SDDV_DichVu REFERENCES DichVu(MaDV),
    SoLuong    INT           NOT NULL CONSTRAINT CK_SDDV_SoLuong CHECK (SoLuong > 0),
    DonGia     DECIMAL(18,0) NOT NULL,                                        -- giá tại thời điểm dùng
    NgaySuDung DATETIME      NOT NULL CONSTRAINT DF_SDDV_NgaySuDung DEFAULT GETDATE()
);

-- [Đăng] Hóa đơn: mỗi phiếu đặt phòng có tối đa 1 hóa đơn
CREATE TABLE HoaDon (
    MaHD         INT IDENTITY(1,1) CONSTRAINT PK_HoaDon PRIMARY KEY,
    MaDatPhong   INT           NOT NULL CONSTRAINT FK_HoaDon_DatPhong REFERENCES DatPhong(MaDatPhong)
                 CONSTRAINT UQ_HoaDon_DatPhong UNIQUE,
    MaNV         INT           NOT NULL CONSTRAINT FK_HoaDon_NhanVien REFERENCES NhanVien(MaNV),
    NgayLap      DATETIME      NOT NULL CONSTRAINT DF_HoaDon_NgayLap DEFAULT GETDATE(),
    TienPhong    DECIMAL(18,0) NOT NULL,
    TienDichVu   DECIMAL(18,0) NOT NULL,
    GiamGia      DECIMAL(18,0) NOT NULL CONSTRAINT DF_HoaDon_GiamGia DEFAULT 0 CONSTRAINT CK_HoaDon_GiamGia CHECK (GiamGia >= 0),
    TongTien     DECIMAL(18,0) NOT NULL,
    PhuongThucTT NVARCHAR(30)  NOT NULL CONSTRAINT CK_HoaDon_PhuongThuc CHECK (PhuongThucTT IN (N'Tiền mặt', N'Chuyển khoản', N'Thẻ'))
);
GO

/* ============================ DỮ LIỆU MẪU ============================ */
SET NOCOUNT ON;

-- Mật khẩu 123456 được băm SHA-256 (khớp với hàm MaHoa.Sha256 trong C#)
DECLARE @mk VARCHAR(64) = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', '123456'), 2);
INSERT NhanVien (HoTen, TenDangNhap, MatKhauHash, VaiTro, SDT) VALUES
(N'Đặng Hải Đăng',    'admin',  @mk, 'Admin',  '0912345678'),
(N'Trần Thị Nguyên',  'letan1', @mk, 'LeTan',  '0987654321'),
(N'Lê Minh Khánh',    'letan2', @mk, 'LeTan',  '0934567890'),
(N'Phạm Thu Hà',      'ketoan', @mk, 'KeToan', '0905123456'),
(N'Vũ Văn Nam',       'letan3', @mk, 'LeTan',  '0977111222');
UPDATE NhanVien SET TrangThai = 0 WHERE TenDangNhap = 'letan3';   -- tài khoản đã nghỉ việc

INSERT LoaiPhong (TenLoai, GiaTheoDem, SoNguoiToiDa, MoTa) VALUES
(N'Standard Đơn', 450000,  1, N'1 giường đơn, 18m2'),
(N'Standard Đôi', 600000,  2, N'1 giường đôi, 22m2'),
(N'Deluxe',       900000,  2, N'Giường King, ban công, 30m2'),
(N'Family',       1300000, 4, N'2 giường đôi, 40m2'),
(N'Suite',        2200000, 4, N'Phòng khách riêng, view thành phố, 60m2');

-- 5 tầng x 6 phòng: tầng 1 = Standard Đơn, ..., tầng 5 = Suite
DECLARE @t INT = 1, @s INT;
WHILE @t <= 5
BEGIN
    SET @s = 1;
    WHILE @s <= 6
    BEGIN
        INSERT Phong (SoPhong, Tang, MaLoaiPhong) VALUES (CAST(@t * 100 + @s AS VARCHAR(10)), @t, @t);
        SET @s += 1;
    END
    SET @t += 1;
END
UPDATE Phong SET TrangThai = 'BaoTri', GhiChu = N'Hỏng điều hòa' WHERE SoPhong = '305';

INSERT KhachHang (HoTen, CCCD, SDT, Email, NgaySinh, GioiTinh, QuocTich) VALUES
(N'Nguyễn Văn An',      '001095001234', '0912000001', 'an.nguyen@gmail.com',    '1995-03-12', N'Nam', N'Việt Nam'),
(N'Trần Thị Bình',      '001196002345', '0912000002', 'binh.tran@gmail.com',    '1996-07-21', N'Nữ',  N'Việt Nam'),
(N'Lê Hoàng Cường',     '031090003456', '0912000003', NULL,                     '1990-11-02', N'Nam', N'Việt Nam'),
(N'Phạm Thị Dung',      '036188004567', '0912000004', 'dung.pham@yahoo.com',    '1988-01-30', N'Nữ',  N'Việt Nam'),
(N'Hoàng Văn Em',       '001099005678', '0912000005', NULL,                     '1999-05-15', N'Nam', N'Việt Nam'),
(N'Vũ Thị Phương',      '001197006789', '0912000006', 'phuong.vu@gmail.com',    '1997-09-09', N'Nữ',  N'Việt Nam'),
(N'Đỗ Minh Giang',      '024085007890', '0912000007', NULL,                     '1985-12-24', N'Nam', N'Việt Nam'),
(N'Bùi Thị Hạnh',       '001192008901', '0912000008', 'hanh.bui@gmail.com',     '1992-04-18', N'Nữ',  N'Việt Nam'),
(N'Ngô Quang Huy',      '001093009012', '0912000009', NULL,                     '1993-06-06', N'Nam', N'Việt Nam'),
(N'Đặng Thị Lan',       '001198010123', '0912000010', 'lan.dang@gmail.com',     '1998-08-08', N'Nữ',  N'Việt Nam'),
(N'Phan Văn Long',      '038087011234', '0912000011', NULL,                     '1987-02-14', N'Nam', N'Việt Nam'),
(N'Mai Thị Mai',        '001191012345', '0912000012', 'mai.mai@gmail.com',      '1991-10-10', N'Nữ',  N'Việt Nam'),
(N'Trịnh Văn Nam',      '001094013456', '0912000013', NULL,                     '1994-03-03', N'Nam', N'Việt Nam'),
(N'Lý Thị Oanh',        '001189014567', '0912000014', 'oanh.ly@gmail.com',      '1989-12-01', N'Nữ',  N'Việt Nam'),
(N'Cao Văn Phúc',       '001096015678', '0912000015', NULL,                     '1996-11-11', N'Nam', N'Việt Nam'),
(N'Dương Thị Quỳnh',    '001100016789', '0912000016', 'quynh.duong@gmail.com',  '2000-01-01', N'Nữ',  N'Việt Nam'),
(N'Hồ Văn Sơn',         '040086017890', '0912000017', NULL,                     '1986-07-07', N'Nam', N'Việt Nam'),
(N'Tạ Thị Thảo',        '001195018901', '0912000018', 'thao.ta@gmail.com',      '1995-05-25', N'Nữ',  N'Việt Nam'),
(N'Kiều Văn Tuấn',      '001092019012', '0912000019', NULL,                     '1992-09-19', N'Nam', N'Việt Nam'),
(N'Lương Thị Uyên',     '001101020123', '0912000020', 'uyen.luong@gmail.com',   '2001-02-28', N'Nữ',  N'Việt Nam'),
(N'John Smith',         'C1234567',     '+14155550101', 'john.smith@mail.com',  '1980-06-15', N'Nam', N'Mỹ'),
(N'Emily Johnson',      'C7654321',     '+14155550102', 'emily.j@mail.com',     '1990-04-04', N'Nữ',  N'Mỹ'),
(N'Kim Min Jun',        'M98765432',    '+821012345678', 'minjun.kim@mail.com', '1993-08-20', N'Nam', N'Hàn Quốc'),
(N'Tanaka Yuki',        'TK1122334',    '+819012345678', NULL,                  '1988-03-17', N'Nữ',  N'Nhật Bản'),
(N'Wang Li',            'E55667788',    '+8613812345678', NULL,                 '1985-10-30', N'Nam', N'Trung Quốc');

INSERT DichVu (TenDV, DonViTinh, DonGia) VALUES
(N'Nước suối',          N'Chai',  15000),
(N'Bia Hà Nội',         N'Lon',   35000),
(N'Ăn sáng buffet',     N'Suất',  150000),
(N'Giặt ủi',            N'Kg',    50000),
(N'Thuê xe máy',        N'Ngày',  150000),
(N'Spa - Massage',      N'Lượt',  400000),
(N'Đưa đón sân bay',    N'Lượt',  300000),
(N'Snack minibar',      N'Gói',   30000);
INSERT DichVu (TenDV, DonViTinh, DonGia, TrangThai) VALUES (N'Karaoke', N'Giờ', 200000, 0);   -- đã ngừng kinh doanh

/* ===================== VÙNG CỦA KHÁNH =====================
   Dữ liệu lịch sử 12 tháng + khách đang ở / đã đặt (Khánh viết ở GĐ1).
   ========================================================== */
GO
