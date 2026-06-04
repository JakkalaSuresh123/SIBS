package com.sibs.model;

public class Cart {

private int cartId;
private int customerId;

private int productId;
private String productName;
private double price;
private int quantity;
private String image;

public int getCartId() {
return cartId;
}

public void setCartId(int cartId) {
this.cartId = cartId;
}

public int getCustomerId() {
return customerId;
}

public void setCustomerId(int customerId) {
this.customerId = customerId;
}

public int getProductId() {
return productId;
}

public void setProductId(int productId) {
this.productId = productId;
}

public String getProductName() {
return productName;
}

public void setProductName(String productName) {
this.productName = productName;
}

public double getPrice() {
return price;
}

public void setPrice(double price) {
this.price = price;
}

public int getQuantity() {
return quantity;
}

public void setQuantity(int quantity) {
this.quantity = quantity;
}

public String getImage() {
return image;
}

public void setImage(String image) {
this.image = image;
}

}