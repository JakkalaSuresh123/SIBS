package com.sibs.model;

public class User {

	private int id;
	private String username;
	private String password;
	private String role;
	private String status;
	private String email;
	private String gender;
	public User()
	{
		
	}
	
	public User(int id,String username,String password,String role,String status,String email,String gender) {
		this.id=id;
		this.username=username;
		this.password=password;
		this.role=role;
		this.status=status;
		this.email=email;
		this.gender=gender;
		
	}
	
	public String getStatus() {
		return status;
	}

	

	public int getId()
	{
		return id;
	}
	
	public void setId(int id)
	{
		this.id=id;
	}

	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getPassword() {
		return password;
	}

	public void setPassword(String password) {
		this.password = password;
	}

	public String getRole() {
		return role;
	}

	public void setRole(String role) {
		this.role = role;
	}

	public void setStatus(String status) {
		
		this.status=status;
	}
	
	public void setEmail(String email)
	{
		this.email=email;
	}
	public String getEmail()
	{
		return email;
	}
	public String getGender() {
		return gender;
	}
	public void setGender(String gender)
	{
		this.gender=gender;
	}
	
	
	
}