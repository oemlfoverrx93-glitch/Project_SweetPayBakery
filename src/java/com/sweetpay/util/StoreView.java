package com.sweetpay.util;

import com.sweetpay.model.Product;
import java.math.BigDecimal;

public final class StoreView {
    private StoreView() {}

    public static BigDecimal price(Product product) {
        return product.getSalePrice() == null ? product.getPrice() : product.getSalePrice();
    }

    public static String image(Product product) {
        String path = product.getMainImage();
        if (path == null || path.isBlank()) return "assets/buoi4/dau.webp";
        switch (path) {
            case "assets/images/products/banh-kem-dau.jpg": return "assets/buoi4/dau.webp";
            case "assets/images/products/tiramisu.jpg": return "assets/buoi4/tiramisu.webp";
            case "assets/images/products/banh-kem-chocolate.jpg": return "assets/buoi4/chocolate.webp";
            default: return path;
        }
    }
}
