<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String pageTitle = "Về tiệm"; %>
<%@include file="store-head.jspf"%>

    <section class="home-story-section mt-0">
        <div class="home-story-copy">
            <span class="sweet-eyebrow">Về SweetPay Bakery</span>
            <h1 class="sweet-page-title">Một tiệm bánh nhỏ với tinh thần chỉn chu.</h1>
            <p>SweetPay Bakery được xây dựng như một không gian mua bánh trực tuyến gọn gàng, nơi khách hàng có thể xem sản phẩm, đặt hàng, thanh toán và theo dõi trạng thái đơn mà không phải nhắn tin qua nhiều kênh khác nhau.</p>

            <a href="<%=base%>/products" class="btn sweet-btn-primary">Khám phá thực đơn</a>
        </div>
        <div class="home-story-image">
            <img src="<%=base%>/assets/images/products/biscotti.jpg" alt="SweetPay Bakery" loading="lazy"
                 onerror="this.onerror=null;this.src='<%=base%>/assets/images/products/banh-kem-dau.jpg';">
        </div>
    </section>

    <section class="home-store-section">
        <div>
            <span class="sweet-eyebrow">Triết lý</span>
            <h2 class="home-section-title">Bánh ngon bắt đầu từ sự đơn giản.</h2>
        </div>
        <div class="home-store-grid">
            <div class="home-store-item">
                <strong>Ít nhiễu</strong>
                <span>Giao diện tập trung vào ảnh bánh, tên món, giá và thao tác mua hàng.</span>
            </div>
            <div class="home-store-item">
                <strong>Thủ công</strong>
                <span>Mỗi sản phẩm được trình bày như một món quà nhỏ, phù hợp sinh nhật, tiệc thân mật và ngày đặc biệt.</span>
            </div>
            <div class="home-store-item">
                <strong>Minh bạch</strong>
                <span>Khách hàng có thể theo dõi giỏ hàng, thanh toán và lịch sử đơn rõ ràng.</span>
            </div>
        </div>
    </section>

    <section class="team-section py-4">
        <span class="sweet-eyebrow d-flex justify-content-center">Đội ngũ</span>
        <h2 class="home-section-title text-center mb-5">Thành viên phát triển</h2>
        <div class="row g-4 justify-content-center">
            <div class="col-md-3 col-sm-6 text-center">
                <div class="member-card">
                    <div class="avatar-wrapper">
                        <img src="<%=base%>/assets/images/mai.jpg" alt="Nguyễn Thị Tuyết Mai">
                    </div>
                    <h5 class="mt-3 mb-1">Nguyễn Thị Tuyết Mai</h5>
                    <p class="text-muted small">B24DCTC069</p>
                </div>
            </div>
            <div class="col-md-3 col-sm-6 text-center">
                <div class="member-card">
                    <div class="avatar-wrapper">
                        <img src="<%=base%>/assets/images/minh.jpg" alt="Trần Tuấn Minh">
                    </div>
                    <h5 class="mt-3 mb-1">Trần Tuấn Minh</h5>
                    <p class="text-muted small">B24DCTC073</p>
                </div>
            </div>
            <div class="col-md-3 col-sm-6 text-center">
                <div class="member-card">
                    <div class="avatar-wrapper">
                        <img src="<%=base%>/assets/images/nhung.jpg" alt="Nguyễn Hữu Thị Phương Nhung">
                    </div>
                    <h5 class="mt-3 mb-1">Nguyễn Hữu Thị Phương Nhung</h5>
                    <p class="text-muted small">B24DCTC079</p>
                </div>
            </div>
            <div class="col-md-3 col-sm-6 text-center">
                <div class="member-card">
                    <div class="avatar-wrapper">
                        <img src="<%=base%>/assets/images/linh.jpg" alt="Lưu Linh Linh">
                    </div>
                    <h5 class="mt-3 mb-1">Lưu Linh Linh</h5>
                    <p class="text-muted small">B24DCTC059</p>
                </div>
            </div>
        </div>
    </section>

</main>
<%@include file="store-foot.jspf"%>
</body>
</html>
