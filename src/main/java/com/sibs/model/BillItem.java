package com.sibs.model;

public class BillItem {

private int itemId;
private int billId;
private int productId;
private int quantity;
private double price;
private double totalPrice;
private String productName;

public String getProductName() {
    return productName;
}

public void setProductName(String productName) {
    this.productName = productName;
}

/* Getter Setter */

public int getItemId() {
return itemId;
}

public void setItemId(int itemId) {
this.itemId = itemId;
}

public int getBillId() {
return billId;
}

public void setBillId(int billId) {
this.billId = billId;
}

public int getProductId() {
return productId;
}

public void setProductId(int productId) {
this.productId = productId;
}

public int getQuantity() {
return quantity;
}

public void setQuantity(int quantity) {
this.quantity = quantity;
}

public double getPrice() {
return price;
}

public void setPrice(double price) {
this.price = price;
}

public double getTotalPrice() {
return totalPrice;
}

public void setTotalPrice(double totalPrice) {
this.totalPrice = totalPrice;
}

}