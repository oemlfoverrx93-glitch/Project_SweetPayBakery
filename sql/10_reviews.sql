USE [SweetPayBakery];
GO
IF OBJECT_ID(N'dbo.product_reviews', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_reviews (
        review_id int IDENTITY PRIMARY KEY,
        order_id int NOT NULL REFERENCES dbo.orders(order_id),
        product_id int NOT NULL REFERENCES dbo.products(product_id),
        rating tinyint NOT NULL CHECK (rating BETWEEN 1 AND 5),
        comment nvarchar(1000) NOT NULL,
        visibility varchar(12) NOT NULL DEFAULT 'pending' CHECK (visibility IN ('pending','visible','hidden')),
        reply nvarchar(1000),
        created_at datetime2 NOT NULL DEFAULT SYSDATETIME(),
        UNIQUE (order_id, product_id)
    );
END;
GO
