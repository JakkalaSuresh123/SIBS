package com.sibs.model;

import java.sql.Timestamp;

public class Settlement {

    private int id;
    private int deliveryBoyId;
    private double amount;
    private Timestamp date;
    private String txnId;
    private String paymentId;
    public String getPaymentId() {
        return paymentId;
    }

    public void setPaymentId(String paymentId) {
        this.paymentId = paymentId;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getDeliveryBoyId() { return deliveryBoyId; }
    public void setDeliveryBoyId(int deliveryBoyId) { this.deliveryBoyId = deliveryBoyId; }

    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }

    public Timestamp getDate() { return date; }
    public void setDate(Timestamp date) { this.date = date; }

    public String getTxnId() { return txnId; }
    public void setTxnId(String txnId) { this.txnId = txnId; }
}