package com.sibs.model;

import java.sql.Timestamp;

public class DeliveryBoy {

    private int id;

    private String name;
    private String phone;
    private String password;

    private String status;

    private String aadhaar;
    private String panNumber;

    private String bankName;
    private String accountHolder;
    private String accountNumber;
    private String ifscCode;

    private String aadhaarFront;
    private String aadhaarBack;

    private String panImage;

    private String licenseFront;
    private String licenseBack;

    private String profileImage;

    private String kycStatus;
    private String rejectReason;
    private String availabilityStatus;

    private Timestamp loginTime;
    private double withdrawnAmount;
    private Timestamp logoutTime;
    public Timestamp getLogoutTime(){

        return logoutTime;
    }

    public void setLogoutTime(
    Timestamp logoutTime){

        this.logoutTime = logoutTime;
    }
    public double getWithdrawnAmount(){

    	return withdrawnAmount;

    	}

    	public void setWithdrawnAmount(
    	double withdrawnAmount){

    	this.withdrawnAmount =
    	withdrawnAmount;

    	}
    public String getAvailabilityStatus() {
        return availabilityStatus;
    }

    public void setAvailabilityStatus(
    String availabilityStatus) {

        this.availabilityStatus =
        availabilityStatus;
    }

    public Timestamp getLoginTime() {
        return loginTime;
    }

    public void setLoginTime(
    Timestamp loginTime) {

        this.loginTime = loginTime;
    }
    public String getRejectReason() {
        return rejectReason;
    }

    public void setRejectReason(
    String rejectReason) {

        this.rejectReason =
        rejectReason;
    }

    /* ID */

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    /* NAME */

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    /* PHONE */

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    /* PASSWORD */

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    /* STATUS */

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    /* AADHAAR */

    public String getAadhaar() {
        return aadhaar;
    }

    public void setAadhaar(String aadhaar) {
        this.aadhaar = aadhaar;
    }

    /* PAN */

    public String getPanNumber() {
        return panNumber;
    }

    public void setPanNumber(String panNumber) {
        this.panNumber = panNumber;
    }

    /* BANK */

    public String getBankName() {
        return bankName;
    }

    public void setBankName(String bankName) {
        this.bankName = bankName;
    }

    /* HOLDER */

    public String getAccountHolder() {
        return accountHolder;
    }

    public void setAccountHolder(String accountHolder) {
        this.accountHolder = accountHolder;
    }

    /* ACCOUNT */

    public String getAccountNumber() {
        return accountNumber;
    }

    public void setAccountNumber(String accountNumber) {
        this.accountNumber = accountNumber;
    }

    /* IFSC */

    public String getIfscCode() {
        return ifscCode;
    }

    public void setIfscCode(String ifscCode) {
        this.ifscCode = ifscCode;
    }

    /* AADHAAR FRONT */

    public String getAadhaarFront() {
        return aadhaarFront;
    }

    public void setAadhaarFront(String aadhaarFront) {
        this.aadhaarFront = aadhaarFront;
    }

    /* AADHAAR BACK */

    public String getAadhaarBack() {
        return aadhaarBack;
    }

    public void setAadhaarBack(String aadhaarBack) {
        this.aadhaarBack = aadhaarBack;
    }

    /* PAN IMAGE */

    public String getPanImage() {
        return panImage;
    }

    public void setPanImage(String panImage) {
        this.panImage = panImage;
    }

    /* LICENSE FRONT */

    public String getLicenseFront() {
        return licenseFront;
    }

    public void setLicenseFront(String licenseFront) {
        this.licenseFront = licenseFront;
    }

    /* LICENSE BACK */

    public String getLicenseBack() {
        return licenseBack;
    }

    public void setLicenseBack(String licenseBack) {
        this.licenseBack = licenseBack;
    }

    /* PROFILE IMAGE */

    public String getProfileImage() {
        return profileImage;
    }

    public void setProfileImage(String profileImage) {
        this.profileImage = profileImage;
    }

    /* KYC STATUS */

    public String getKycStatus() {
        return kycStatus;
    }

    public void setKycStatus(String kycStatus) {
        this.kycStatus = kycStatus;
    }
}