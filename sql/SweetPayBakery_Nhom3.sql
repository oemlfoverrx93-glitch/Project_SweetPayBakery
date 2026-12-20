-- SweetPayBakery | SQL Server 2022 | Run the entire file in SSMS.
USE master;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_ID(N'SweetPayBakery') IS NOT NULL
    THROW 50001, N'SweetPayBakery đã tồn tại. Dừng để bảo vệ dữ liệu.', 1;
EXEC(N'CREATE DATABASE [SweetPayBakery]');
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC [SweetPayBakery].sys.sp_executesql N'
CREATE TABLE dbo.[cancellation_requests] (
    [order_id] int NOT NULL,
    [reason] nvarchar(500) NOT NULL,
    [status] varchar(20) NOT NULL DEFAULT (''requested''),
    [requested_at] datetime2(7) NOT NULL DEFAULT (sysdatetime()),
    [reviewed_at] datetime2(7) NULL,
    [reviewed_by] int NULL,
    [review_note] nvarchar(500) NULL,
    PRIMARY KEY ([order_id]),
    CHECK ([status]=''rejected'' OR [status]=''approved'' OR [status]=''requested'')
);

CREATE TABLE dbo.[categories] (
    [category_id] int IDENTITY(1,1) NOT NULL,
    [category_name] nvarchar(100) NOT NULL,
    [slug] nvarchar(100) NULL,
    [description] nvarchar(255) NULL,
    [image_url] nvarchar(255) NULL,
    [status] bit NULL DEFAULT ((1)),
    PRIMARY KEY ([category_id]),
    UNIQUE ([slug])
);

CREATE TABLE dbo.[deliveries] (
    [order_id] int NOT NULL,
    [driver_id] int NOT NULL,
    [assigned_at] datetime2(7) NOT NULL DEFAULT (sysdatetime()),
    [picked_up_at] datetime2(7) NULL,
    [delivered_at] datetime2(7) NULL,
    [failed_at] datetime2(7) NULL,
    [failure_reason] nvarchar(500) NULL,
    [cod_collected_at] datetime2(7) NULL,
    [cod_remitted_at] datetime2(7) NULL,
    [cod_remitted_by] int NULL,
    [cod_remit_reference] nvarchar(100) NULL,
    PRIMARY KEY ([order_id])
);

CREATE TABLE dbo.[inventory] (
    [inventory_id] int IDENTITY(1,1) NOT NULL,
    [product_id] int NOT NULL,
    [quantity_in_stock] int NOT NULL DEFAULT ((0)),
    [min_stock_level] int NULL DEFAULT ((5)),
    [last_restock_date] datetime NULL DEFAULT (getdate()),
    [expiration_date] datetime NULL,
    [updated_at] datetime NULL DEFAULT (getdate()),
    PRIMARY KEY ([inventory_id]),
    CHECK ([quantity_in_stock]>=(0))
);

CREATE TABLE dbo.[inventory_events] (
    [event_id] int IDENTITY(1,1) NOT NULL,
    [product_id] int NOT NULL,
    [actor_id] int NOT NULL,
    [quantity_before] int NOT NULL,
    [quantity_after] int NOT NULL,
    [note] nvarchar(500) NOT NULL,
    [created_at] datetime2(7) NOT NULL DEFAULT (sysdatetime()),
    PRIMARY KEY ([event_id])
);

CREATE TABLE dbo.[order_details] (
    [order_detail_id] int IDENTITY(1,1) NOT NULL,
    [order_id] int NOT NULL,
    [product_id] int NOT NULL,
    [quantity] int NOT NULL,
    [unit_price] decimal(18,2) NOT NULL,
    [line_total] AS ([quantity]*[unit_price]),
    PRIMARY KEY ([order_detail_id]),
    CHECK ([quantity]>(0))
);

CREATE TABLE dbo.[order_events] (
    [event_id] int IDENTITY(1,1) NOT NULL,
    [order_id] int NOT NULL,
    [actor_id] int NULL,
    [action] varchar(40) NOT NULL,
    [from_status] varchar(30) NULL,
    [to_status] varchar(30) NULL,
    [note] nvarchar(500) NULL,
    [created_at] datetime2(7) NOT NULL DEFAULT (sysdatetime()),
    PRIMARY KEY ([event_id])
);

CREATE TABLE dbo.[orders] (
    [order_id] int IDENTITY(1,1) NOT NULL,
    [user_id] int NOT NULL,
    [voucher_id] int NULL,
    [order_code] nvarchar(50) NOT NULL,
    [recipient_name] nvarchar(100) NOT NULL,
    [recipient_phone] nvarchar(20) NOT NULL,
    [shipping_address] nvarchar(255) NOT NULL,
    [receive_method] nvarchar(50) NULL,
    [receive_time] datetime NULL,
    [subtotal] decimal(18,2) NOT NULL DEFAULT ((0)),
    [discount_amount] decimal(18,2) NULL DEFAULT ((0)),
    [shipping_fee] decimal(18,2) NULL DEFAULT ((0)),
    [total_amount] decimal(18,2) NOT NULL,
    [order_status] nvarchar(30) NULL DEFAULT (''pending''),
    [payment_status] nvarchar(30) NULL DEFAULT (''unpaid''),
    [note] nvarchar(255) NULL,
    [order_date] datetime NULL DEFAULT (getdate()),
    PRIMARY KEY ([order_id]),
    UNIQUE ([order_code]),
    CHECK ([payment_status]=''refunded'' OR [payment_status]=''failed'' OR [payment_status]=''paid'' OR [payment_status]=''unpaid'' OR [payment_status]=''pending''),
    CHECK ([order_status]=''cancelled'' OR [order_status]=''completed'' OR [order_status]=''delivery_failed'' OR [order_status]=''shipping'' OR [order_status]=''ready_for_pickup'' OR [order_status]=''ready_for_delivery'' OR [order_status]=''preparing'' OR [order_status]=''confirmed'' OR [order_status]=''pending'')
);

CREATE TABLE dbo.[payment_attempts] (
    [reference] varchar(64) NOT NULL,
    [order_id] int NOT NULL,
    [amount] decimal(18,2) NOT NULL,
    [status] varchar(20) NOT NULL DEFAULT (''pending''),
    [transaction_no] varchar(100) NULL,
    [response_code] varchar(10) NULL,
    [duplicate_payment] bit NOT NULL DEFAULT ((0)),
    [created_at] datetime2(7) NOT NULL DEFAULT (sysdatetime()),
    [expires_at] datetime2(7) NOT NULL,
    [completed_at] datetime2(7) NULL,
    PRIMARY KEY ([reference]),
    CHECK ([amount]>(0)),
    CHECK ([status]=''failed'' OR [status]=''succeeded'' OR [status]=''pending'')
);

CREATE TABLE dbo.[payment_reconciliations] (
    [reconciliation_id] int IDENTITY(1,1) NOT NULL,
    [order_id] int NOT NULL,
    [kind] varchar(30) NOT NULL,
    [amount] decimal(18,2) NOT NULL,
    [reference] nvarchar(100) NOT NULL,
    [note] nvarchar(500) NULL,
    [actor_id] int NOT NULL,
    [created_at] datetime2(7) NOT NULL DEFAULT (sysdatetime()),
    PRIMARY KEY ([reconciliation_id]),
    UNIQUE ([order_id], [kind]),
    CHECK ([kind]=''pickup_cod'' OR [kind]=''refund'' OR [kind]=''bank_confirm'')
);

CREATE TABLE dbo.[payments] (
    [payment_id] int IDENTITY(1,1) NOT NULL,
    [order_id] int NOT NULL,
    [payment_method] nvarchar(30) NOT NULL,
    [amount] decimal(18,2) NOT NULL DEFAULT ((0)),
    [payment_status] nvarchar(30) NOT NULL DEFAULT (''pending''),
    [transaction_code] nvarchar(100) NULL,
    [paid_at] datetime NULL,
    [created_at] datetime NOT NULL DEFAULT (getdate()),
    PRIMARY KEY ([payment_id]),
    UNIQUE ([order_id]),
    CHECK ([payment_method]=''VNPAY'' OR [payment_method]=''MOMO'' OR [payment_method]=''BANK_TRANSFER'' OR [payment_method]=''COD''),
    CHECK ([payment_status]=''refunded'' OR [payment_status]=''failed'' OR [payment_status]=''paid'' OR [payment_status]=''unpaid'' OR [payment_status]=''pending'')
);

CREATE TABLE dbo.[product_images] (
    [image_id] int IDENTITY(1,1) NOT NULL,
    [product_id] int NOT NULL,
    [image_url] nvarchar(255) NOT NULL,
    [is_main] bit NULL DEFAULT ((0)),
    [sort_order] int NULL DEFAULT ((1)),
    PRIMARY KEY ([image_id])
);

CREATE TABLE dbo.[products] (
    [product_id] int IDENTITY(1,1) NOT NULL,
    [category_id] int NOT NULL,
    [product_name] nvarchar(150) NOT NULL,
    [sku] nvarchar(50) NULL,
    [slug] nvarchar(150) NULL,
    [description] nvarchar(max) NULL,
    [price] decimal(18,2) NOT NULL,
    [sale_price] decimal(18,2) NULL,
    [flavor] nvarchar(100) NULL,
    [size] nvarchar(50) NULL,
    [status] bit NULL DEFAULT ((1)),
    [created_at] datetime NULL DEFAULT (getdate()),
    PRIMARY KEY ([product_id]),
    UNIQUE ([slug]),
    UNIQUE ([sku]),
    CHECK ([price]>=(0)),
    CHECK ([sale_price]>=(0))
);

CREATE TABLE dbo.[roles] (
    [role_id] int IDENTITY(1,1) NOT NULL,
    [role_name] nvarchar(50) NOT NULL,
    [description] nvarchar(255) NULL,
    PRIMARY KEY ([role_id]),
    UNIQUE ([role_name])
);

CREATE TABLE dbo.[users] (
    [user_id] int IDENTITY(1,1) NOT NULL,
    [role_id] int NOT NULL,
    [full_name] nvarchar(100) NOT NULL,
    [email] nvarchar(100) NOT NULL,
    [phone] nvarchar(20) NULL,
    [password_hash] nvarchar(255) NOT NULL,
    [address] nvarchar(255) NULL,
    [status] bit NULL DEFAULT ((1)),
    [created_at] datetime NULL DEFAULT (getdate()),
    [google_sub] nvarchar(100) NULL,
    [auth_provider] nvarchar(30) NULL,
    [avatar_url] nvarchar(255) NULL,
    [email_verified] bit NOT NULL DEFAULT ((0)),
    [last_login_at] datetime NULL,
    PRIMARY KEY ([user_id]),
    UNIQUE ([email])
);

CREATE TABLE dbo.[vouchers] (
    [voucher_id] int IDENTITY(1,1) NOT NULL,
    [code] nvarchar(50) NOT NULL,
    [voucher_name] nvarchar(100) NOT NULL,
    [discount_type] nvarchar(20) NOT NULL,
    [discount_value] decimal(18,2) NOT NULL,
    [min_order_value] decimal(18,2) NULL DEFAULT ((0)),
    [max_discount] decimal(18,2) NULL,
    [quantity] int NULL DEFAULT ((0)),
    [start_date] datetime NULL,
    [end_date] datetime NULL,
    [status] bit NULL DEFAULT ((1)),
    PRIMARY KEY ([voucher_id]),
    UNIQUE ([code]),
    CHECK ([discount_type]=''fixed'' OR [discount_type]=''percent''),
    CHECK ([discount_value]>(0)),
    CHECK ([end_date]>=[start_date])
);
';
    EXEC [SweetPayBakery].sys.sp_executesql N'
CREATE INDEX [IX_deliveries_driver] ON dbo.[deliveries] ([driver_id], [order_id]);
CREATE INDEX [IX_order_events_order] ON dbo.[order_events] ([order_id], [event_id]);
CREATE INDEX [IX_payment_attempts_order] ON dbo.[payment_attempts] ([order_id], [created_at]);
CREATE UNIQUE INDEX [UX_payment_attempts_transaction] ON dbo.[payment_attempts] ([transaction_no]) WHERE ([transaction_no] IS NOT NULL AND [status]=''succeeded'');
CREATE UNIQUE INDEX [UQ_users_google_sub] ON dbo.[users] ([google_sub]) WHERE ([google_sub] IS NOT NULL);
ALTER TABLE dbo.[users] ADD FOREIGN KEY ([role_id]) REFERENCES dbo.[roles] ([role_id]);
ALTER TABLE dbo.[deliveries] ADD FOREIGN KEY ([driver_id]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[deliveries] ADD FOREIGN KEY ([cod_remitted_by]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[cancellation_requests] ADD FOREIGN KEY ([reviewed_by]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[order_events] ADD FOREIGN KEY ([actor_id]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[payment_reconciliations] ADD FOREIGN KEY ([actor_id]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[inventory_events] ADD FOREIGN KEY ([actor_id]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[orders] ADD FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([user_id]);
ALTER TABLE dbo.[products] ADD FOREIGN KEY ([category_id]) REFERENCES dbo.[categories] ([category_id]);
ALTER TABLE dbo.[inventory_events] ADD FOREIGN KEY ([product_id]) REFERENCES dbo.[products] ([product_id]);
ALTER TABLE dbo.[product_images] ADD FOREIGN KEY ([product_id]) REFERENCES dbo.[products] ([product_id]);
ALTER TABLE dbo.[order_details] ADD FOREIGN KEY ([product_id]) REFERENCES dbo.[products] ([product_id]);
ALTER TABLE dbo.[inventory] ADD FOREIGN KEY ([product_id]) REFERENCES dbo.[products] ([product_id]);
ALTER TABLE dbo.[orders] ADD FOREIGN KEY ([voucher_id]) REFERENCES dbo.[vouchers] ([voucher_id]);
ALTER TABLE dbo.[payments] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
ALTER TABLE dbo.[deliveries] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
ALTER TABLE dbo.[cancellation_requests] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
ALTER TABLE dbo.[order_events] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
ALTER TABLE dbo.[payment_attempts] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
ALTER TABLE dbo.[payment_reconciliations] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
ALTER TABLE dbo.[order_details] ADD FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([order_id]);
';
    EXEC [SweetPayBakery].sys.sp_executesql N'
SET IDENTITY_INSERT dbo.[roles] ON;
INSERT INTO dbo.[roles] ([role_id], [role_name], [description]) VALUES
(1, N''admin'', N''Quản trị hệ thống''),
(2, N''customer'', N''Khách hàng''),
(3, N''store_staff'', N''Nhân viên cửa hàng''),
(4, N''delivery_staff'', N''Nhân viên giao hàng'');
SET IDENTITY_INSERT dbo.[roles] OFF;

SET IDENTITY_INSERT dbo.[categories] ON;
INSERT INTO dbo.[categories] ([category_id], [category_name], [slug], [description], [image_url], [status]) VALUES
(1, N''Bánh kem'', N''banh-kem'', N''Các loại bánh kem sinh nhật'', N''assets/images/cake-category.jpg'', 1),
(2, N''Bánh ngọt'', N''banh-ngot'', N''Các loại bánh ngọt hàng ngày'', N''assets/images/sweet-category.jpg'', 1),
(3, N''Cookie'', N''cookie'', N''CÃ¡c loáº¡i bÃ¡nh quy'', NULL, 1),
(4, N''Demo báo cáo'', N''demo-bao-cao'', N''Sản phẩm dùng cho dữ liệu báo cáo demo'', NULL, 1);
SET IDENTITY_INSERT dbo.[categories] OFF;

SET IDENTITY_INSERT dbo.[products] ON;
INSERT INTO dbo.[products] ([product_id], [category_id], [product_name], [sku], [slug], [description], [price], [sale_price], [flavor], [size], [status], [created_at]) VALUES
(1, 1, N''Bánh kem dâu'', N''CAKE001'', N''banh-kem-dau'', N''Bánh kem vị dâu mềm nhẹ'', 350000.00, 320000.00, N''Dâu'', N''16cm'', 1, N''2026-04-05T16:46:07.450''),
(2, 2, N''Cupcake vani'', N''SWEET001'', N''cupcake-vani'', N''Cupcake vani mềm xốp'', 45000.00, 39000.00, N''Vani'', N''1 cái'', 1, N''2026-04-05T16:46:07.450''),
(4, 1, N''Bánh kem chocolate'', N''SP002'', N''banh-kem-chocolate'', N''Bánh kem chocolate đậm vị'', 280000.00, 250000.00, N''Chocolate'', N''18cm'', 1, N''2026-04-09T03:47:45.073''),
(6, 3, N''Cookie bơ'', N''SP004'', N''cookie-bo'', N''Cookie bơ giòn thơm'', 45000.00, 40000.00, N''Bơ'', N''Hộp'', 1, N''2026-04-09T03:47:45.073''),
(7, 1, N''Bánh kem matcha'', N''SP013'', N''banh-kem-matcha'', N''Bánh kem matcha thơm trà xanh'', 300000.00, 275000.00, N''Matcha'', N''18cm'', 1, N''2026-04-09T03:50:39.170''),
(8, 1, N''Bánh kem xoài'', N''SP014'', N''banh-kem-xoai'', N''Bánh kem xoài tươi mát'', 290000.00, 260000.00, N''Xoài'', N''18cm'', 1, N''2026-04-09T03:50:39.170''),
(9, 2, N''Cupcake chocolate'', N''SP015'', N''cupcake-chocolate'', N''Cupcake chocolate mềm mịn'', 38000.00, 33000.00, N''Chocolate'', N''1 cái'', 1, N''2026-04-09T03:50:39.173''),
(10, 2, N''Su kem trà xanh'', N''SP016'', N''su-kem-tra-xanh'', N''Bánh su kem vị trà xanh'', 28000.00, 25000.00, N''Trà xanh'', N''1 cái'', 1, N''2026-04-09T03:50:39.173''),
(11, 2, N''Tiramisu mini'', N''SP017'', N''tiramisu-mini'', N''Tiramisu vị cà phê nhẹ'', 55000.00, 50000.00, N''Cà phê'', N''1 phần'', 1, N''2026-04-09T03:50:39.173''),
(12, 3, N''Cookie chocolate chip'', N''SP018'', N''cookie-chocolate-chip'', N''Bánh quy chocolate chip'', 50000.00, 45000.00, N''Chocolate'', N''Hộp'', 1, N''2026-04-09T03:50:39.173''),
(13, 3, N''Cookie matcha'', N''SP019'', N''cookie-matcha'', N''Bánh quy matcha thơm dịu'', 52000.00, 47000.00, N''Matcha'', N''Hộp'', 1, N''2026-04-09T03:50:39.173''),
(14, 3, N''Biscotti hạnh nhân'', N''SP020'', N''biscotti-hanh-nhan'', N''Biscotti giòn với hạnh nhân'', 60000.00, 55000.00, N''Hạnh nhân'', N''Hộp'', 1, N''2026-04-09T03:50:39.173''),
(15, 1, N''Auto Upload Test'', N''SPAUTO26229'', N''auto-upload-9754'', N''Auto upload test'', 110000.00, 95000.00, N''Test'', N''Mini'', 0, N''2026-04-09T14:42:53.260''),
(16, 2, N''Bánh mì bơ'', N''SP069'', N''banh-mi-bo'', N''Ngọt ngào, tan chảy'', 20000.00, 12000.00, N''Ngọt'', N''1 Hộp'', 1, N''2026-04-09T18:21:52.923''),
(19, 4, N''Combo bánh demo báo cáo'', N''DEMO-TOP-CUSTOMER'', N''combo-banh-demo-bao-cao'', N''Sản phẩm ảo để tạo chi tiết đơn hàng demo'', 250000.00, NULL, N''Tổng hợp'', N''Combo'', 1, N''2026-06-18T09:16:32.380'');
SET IDENTITY_INSERT dbo.[products] OFF;

SET IDENTITY_INSERT dbo.[product_images] ON;
INSERT INTO dbo.[product_images] ([image_id], [product_id], [image_url], [is_main], [sort_order]) VALUES
(13, 1, N''assets/images/products/banh-kem-dau.jpg'', 1, 1),
(14, 4, N''assets/images/products/banh-kem-chocolate.jpg'', 1, 1),
(15, 2, N''assets/images/products/cupcake-vani.jpg'', 1, 1),
(16, 6, N''assets/images/products/cookie-bo.jpg'', 1, 1),
(17, 7, N''assets/images/products/banhkemmatcha.jpg'', 1, 1),
(18, 8, N''assets/images/products/banhkemxoai.jpg'', 1, 1),
(19, 9, N''assets/images/products/cupcakechoco.jpg'', 1, 1),
(20, 10, N''assets/images/products/sukemtraxanh.jpg'', 1, 1),
(21, 11, N''assets/images/products/tiramisu.jpg'', 1, 1),
(22, 12, N''assets/images/products/cookiechocochip.jpg'', 1, 1),
(23, 13, N''assets/images/products/cookiematcha.jpg'', 1, 1),
(24, 14, N''assets/images/products/biscotti.jpg'', 1, 1),
(26, 16, N''assets/images/products/bo.jpg'', 1, 1);
SET IDENTITY_INSERT dbo.[product_images] OFF;

SET IDENTITY_INSERT dbo.[inventory] ON;
INSERT INTO dbo.[inventory] ([inventory_id], [product_id], [quantity_in_stock], [min_stock_level], [last_restock_date], [expiration_date], [updated_at]) VALUES
(1, 7, 50, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-04-09T03:50:39.210''),
(2, 8, 50, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-04-09T03:50:39.210''),
(3, 14, 47, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-06-17T02:08:34.320''),
(4, 12, 50, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-04-09T03:50:39.210''),
(5, 13, 49, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-06-11T15:39:03.413''),
(6, 9, 50, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-04-09T03:50:39.210''),
(7, 10, 50, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-04-09T03:50:39.210''),
(8, 11, 48, 5, N''2026-04-09T03:50:39.210'', NULL, N''2026-09-04T08:40:42.660''),
(9, 15, 7, 5, N''2026-04-09T14:42:53.273'', NULL, N''2026-04-09T14:42:53.273''),
(10, 16, 0, 5, N''2026-04-09T18:21:52.937'', NULL, N''2026-04-28T05:34:33.327''),
(13, 19, 999, 5, N''2026-06-18T09:16:32.380'', NULL, N''2026-06-18T09:16:32.380'');
SET IDENTITY_INSERT dbo.[inventory] OFF;

INSERT INTO dbo.users (role_id,full_name,email,password_hash,status) VALUES
(1,N''Admin SweetPay'',''admin@sweetpay.com'',''pbkdf2$210000$hF1USWRcTULTuszViHC6Qw==$WLl7LDUQxiddACbemyNWep2fO5qVd+LJGBX2Aj4MB+I='',1),
(2,N''Khách hàng thử nghiệm'',''customer@sweetpay.test'',''pbkdf2$210000$SJJNGUd7WCAAEe14HOEgqQ==$QWz8nD6z0KIC+//xT8j5ai3nClnRFxPMY4NEUbsdPkA='',1);
';
    EXEC [SweetPayBakery].sys.sp_executesql N'

SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;

DECLARE @customerRoleId INT;
SELECT @customerRoleId = role_id FROM roles WHERE role_name = N''customer'';

IF @customerRoleId IS NULL
BEGIN
    INSERT INTO roles (role_name, description)
    VALUES (N''customer'', N''Khách hàng'');

    SET @customerRoleId = SCOPE_IDENTITY();
END;

DECLARE @categoryId INT;
SELECT @categoryId = category_id FROM categories WHERE slug = ''demo-bao-cao'';

IF @categoryId IS NULL
BEGIN
    INSERT INTO categories (category_name, slug, description, status)
    VALUES (N''Demo báo cáo'', ''demo-bao-cao'', N''Sản phẩm dùng cho dữ liệu báo cáo demo'', 1);

    SET @categoryId = SCOPE_IDENTITY();
END;

DECLARE @productId INT;
SELECT @productId = product_id FROM products WHERE sku = ''DEMO-TOP-CUSTOMER'';

IF @productId IS NULL
BEGIN
    INSERT INTO products (category_id, product_name, sku, slug, description, price, sale_price, flavor, size, status, created_at)
    VALUES (@categoryId, N''Combo bánh demo báo cáo'', ''DEMO-TOP-CUSTOMER'', ''combo-banh-demo-bao-cao'',
            N''Sản phẩm ảo để tạo chi tiết đơn hàng demo'', 250000, NULL, N''Tổng hợp'', N''Combo'', 1, GETDATE());

    SET @productId = SCOPE_IDENTITY();
END;

IF OBJECT_ID(N''dbo.inventory'', N''U'') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM inventory WHERE product_id = @productId)
BEGIN
    INSERT INTO inventory (product_id, quantity_in_stock, min_stock_level, last_restock_date, expiration_date, updated_at)
    VALUES (@productId, 999, 5, GETDATE(), NULL, GETDATE());
END;

DECLARE @DemoCustomers TABLE (
    Email NVARCHAR(100) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    Address NVARCHAR(255) NOT NULL
);

INSERT INTO @DemoCustomers (Email, FullName, Phone, Address)
VALUES
(N''demo.top01@sweetpay.test'', N''Nguyễn Minh Anh'', N''0901000001'', N''12 Phan Đình Phùng, Hà Nội''),
(N''demo.top02@sweetpay.test'', N''Trần Quốc Bình'', N''0901000002'', N''24 Nguyễn Huệ, TP. Hồ Chí Minh''),
(N''demo.top03@sweetpay.test'', N''Lê Thu Chi'', N''0901000003'', N''36 Lê Lợi, Đà Nẵng''),
(N''demo.top04@sweetpay.test'', N''Phạm Hải Đăng'', N''0901000004'', N''48 Hai Bà Trưng, Hà Nội''),
(N''demo.top05@sweetpay.test'', N''Hoàng Ngọc Hà'', N''0901000005'', N''60 Trần Phú, Hải Phòng''),
(N''demo.top06@sweetpay.test'', N''Vũ Gia Hân'', N''0901000006'', N''72 Pasteur, TP. Hồ Chí Minh''),
(N''demo.top07@sweetpay.test'', N''Đỗ Nhật Khang'', N''0901000007'', N''84 Nguyễn Trãi, Hà Nội''),
(N''demo.top08@sweetpay.test'', N''Bùi Thanh Lam'', N''0901000008'', N''96 Hùng Vương, Huế''),
(N''demo.top09@sweetpay.test'', N''Phan Mai Linh'', N''0901000009'', N''108 Cầu Giấy, Hà Nội''),
(N''demo.top10@sweetpay.test'', N''Đặng Đức Long'', N''0901000010'', N''120 Lý Thường Kiệt, Đà Nẵng''),
(N''demo.top11@sweetpay.test'', N''Võ Bảo Ngân'', N''0901000011'', N''132 Điện Biên Phủ, TP. Hồ Chí Minh''),
(N''demo.top12@sweetpay.test'', N''Lý Hoài Nam'', N''0901000012'', N''144 Nguyễn Văn Cừ, Cần Thơ'');

INSERT INTO users (role_id, full_name, email, phone, password_hash, address, status, created_at)
SELECT @customerRoleId, c.FullName, c.Email, c.Phone, N''pbkdf2$210000$/CmzMK5JEjTGLyiCvocuAg==$i4O3OI4SqpQQUlJmzPTC8/cyNAORbvfsY/GzQcXJwBo='', c.Address, 1, GETDATE()
FROM @DemoCustomers c
WHERE NOT EXISTS (SELECT 1 FROM users u WHERE u.email = c.Email);

DECLARE @DemoOrders TABLE (
    Email NVARCHAR(100) NOT NULL,
    OrderCode NVARCHAR(50) PRIMARY KEY,
    Subtotal DECIMAL(18,2) NOT NULL,
    DiscountAmount DECIMAL(18,2) NOT NULL,
    ShippingFee DECIMAL(18,2) NOT NULL,
    OrderStatus NVARCHAR(30) NOT NULL,
    OrderDate DATETIME NOT NULL,
    PaymentStatus NVARCHAR(30) NOT NULL,
    PaymentMethod NVARCHAR(30) NOT NULL
);

INSERT INTO @DemoOrders (Email, OrderCode, Subtotal, DiscountAmount, ShippingFee, OrderStatus, OrderDate, PaymentStatus, PaymentMethod)
VALUES
(N''demo.top01@sweetpay.test'', N''DEMO-TOP-001-A'', 2400000, 0, 0, N''completed'', ''2026-06-03T10:15:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top01@sweetpay.test'', N''DEMO-TOP-001-B'', 1100000, 0, 0, N''completed'', ''2026-06-12T15:30:00'', N''paid'', N''COD''),
(N''demo.top02@sweetpay.test'', N''DEMO-TOP-002-A'', 3100000, 0, 0, N''completed'', ''2026-06-05T11:00:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top03@sweetpay.test'', N''DEMO-TOP-003-A'', 2800000, 0, 0, N''completed'', ''2026-06-08T09:40:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top04@sweetpay.test'', N''DEMO-TOP-004-A'', 2450000, 0, 0, N''completed'', ''2026-06-09T14:05:00'', N''paid'', N''COD''),
(N''demo.top05@sweetpay.test'', N''DEMO-TOP-005-A'', 2200000, 0, 0, N''completed'', ''2026-06-11T16:20:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top06@sweetpay.test'', N''DEMO-TOP-006-A'', 1950000, 0, 0, N''completed'', ''2026-06-13T08:45:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top07@sweetpay.test'', N''DEMO-TOP-007-A'', 1700000, 0, 0, N''completed'', ''2026-06-14T13:10:00'', N''paid'', N''COD''),
(N''demo.top08@sweetpay.test'', N''DEMO-TOP-008-A'', 1450000, 0, 0, N''completed'', ''2026-06-15T17:30:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top09@sweetpay.test'', N''DEMO-TOP-009-A'', 1200000, 0, 0, N''completed'', ''2026-06-16T10:25:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top10@sweetpay.test'', N''DEMO-TOP-010-A'', 980000, 0, 0, N''completed'', ''2026-06-17T12:00:00'', N''paid'', N''COD''),
(N''demo.top11@sweetpay.test'', N''DEMO-TOP-011-A'', 750000, 0, 0, N''completed'', ''2026-06-18T09:10:00'', N''paid'', N''BANK_TRANSFER''),
(N''demo.top12@sweetpay.test'', N''DEMO-TOP-012-A'', 520000, 0, 0, N''completed'', ''2026-06-18T18:00:00'', N''paid'', N''COD''),
(N''demo.top12@sweetpay.test'', N''DEMO-TOP-012-X'', 9000000, 0, 0, N''cancelled'', ''2026-06-10T18:00:00'', N''refunded'', N''BANK_TRANSFER''),
(N''demo.top01@sweetpay.test'', N''DEMO-TOP-001-OLD'', 5000000, 0, 0, N''completed'', ''2026-05-20T18:00:00'', N''paid'', N''BANK_TRANSFER'');

IF EXISTS (
    SELECT 1
    FROM sys.computed_columns
    WHERE object_id = OBJECT_ID(''dbo.orders'')
      AND name = ''total_amount''
)
BEGIN
    INSERT INTO orders (
        user_id, voucher_id, order_code, recipient_name, recipient_phone, shipping_address,
        receive_method, receive_time, subtotal, discount_amount, shipping_fee,
        order_status, note, order_date
    )
    SELECT u.user_id, NULL, d.OrderCode, u.full_name, u.phone, u.address,
           N''delivery'', NULL, d.Subtotal, d.DiscountAmount, d.ShippingFee,
           d.OrderStatus, N''Dữ liệu ảo cho báo cáo top khách hàng'', d.OrderDate
    FROM @DemoOrders d
    INNER JOIN users u ON u.email = d.Email
    WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_code = d.OrderCode);
END
ELSE
BEGIN
    INSERT INTO orders (
        user_id, voucher_id, order_code, recipient_name, recipient_phone, shipping_address,
        receive_method, receive_time, subtotal, discount_amount, shipping_fee, total_amount,
        order_status, note, order_date
    )
    SELECT u.user_id, NULL, d.OrderCode, u.full_name, u.phone, u.address,
           N''delivery'', NULL, d.Subtotal, d.DiscountAmount, d.ShippingFee,
           CASE WHEN d.Subtotal - d.DiscountAmount + d.ShippingFee < 0 THEN 0 ELSE d.Subtotal - d.DiscountAmount + d.ShippingFee END,
           d.OrderStatus, N''Dữ liệu ảo cho báo cáo top khách hàng'', d.OrderDate
    FROM @DemoOrders d
    INNER JOIN users u ON u.email = d.Email
    WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_code = d.OrderCode);
END;

IF COL_LENGTH(''dbo.orders'', ''total_amount'') IS NOT NULL
   AND NOT EXISTS (
       SELECT 1
       FROM sys.computed_columns
       WHERE object_id = OBJECT_ID(''dbo.orders'')
         AND name = ''total_amount''
   )
BEGIN
    UPDATE orders
    SET total_amount = CASE
        WHEN subtotal - discount_amount + shipping_fee < 0 THEN 0
        ELSE subtotal - discount_amount + shipping_fee
    END
    WHERE order_code LIKE N''DEMO-TOP-%'';
END;

INSERT INTO payments (order_id, payment_method, amount, payment_status, transaction_code, paid_at, created_at)
SELECT o.order_id, d.PaymentMethod,
       CASE WHEN d.Subtotal - d.DiscountAmount + d.ShippingFee < 0 THEN 0 ELSE d.Subtotal - d.DiscountAmount + d.ShippingFee END,
       d.PaymentStatus,
       d.OrderCode + N''-PAY'',
       CASE WHEN d.PaymentStatus = N''paid'' THEN d.OrderDate ELSE NULL END,
       d.OrderDate
FROM @DemoOrders d
INNER JOIN orders o ON o.order_code = d.OrderCode
WHERE NOT EXISTS (SELECT 1 FROM payments p WHERE p.order_id = o.order_id);

INSERT INTO order_details (order_id, product_id, quantity, unit_price)
SELECT o.order_id, @productId, 1, d.Subtotal
FROM @DemoOrders d
INNER JOIN orders o ON o.order_code = d.OrderCode
WHERE NOT EXISTS (
    SELECT 1
    FROM order_details od
    WHERE od.order_id = o.order_id
      AND od.product_id = @productId
);

PRINT N''Demo top customers seed completed. Use date range 2026-06-01 to 2026-06-18 on Admin Dashboard.'';
';
    EXEC [SweetPayBakery].sys.sp_executesql N'
UPDATE o SET payment_status=p.payment_status FROM dbo.orders o JOIN dbo.payments p ON p.order_id=o.order_id;
';
    EXEC [SweetPayBakery].sys.sp_executesql N'
IF OBJECT_ID(N''dbo.product_reviews'', N''U'') IS NULL
BEGIN
    CREATE TABLE dbo.product_reviews (
        review_id int IDENTITY PRIMARY KEY,
        order_id int NOT NULL REFERENCES dbo.orders(order_id),
        product_id int NOT NULL REFERENCES dbo.products(product_id),
        rating tinyint NOT NULL CHECK (rating BETWEEN 1 AND 5),
        comment nvarchar(1000) NOT NULL,
        visibility varchar(12) NOT NULL DEFAULT ''pending'' CHECK (visibility IN (''pending'',''visible'',''hidden'')),
        reply nvarchar(1000),
        created_at datetime2 NOT NULL DEFAULT SYSDATETIME(),
        UNIQUE (order_id, product_id)
    );
END;';
    COMMIT;
    PRINT N'Đã tạo SweetPayBakery.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO
