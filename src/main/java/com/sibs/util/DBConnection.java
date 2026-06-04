package com.sibs.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
	private static final String url="jdbc:mysql://localhost:3306/billing_system";
	private static final String username="root";
	private static final String password="Lucky@2848";

	public static Connection getConnection() {
		
		
		Connection con=null;
		
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			con=DriverManager.getConnection(url,username,password);
			System.out.println("Database Connected Successfully");
		} catch (Exception e) {
			System.out.println("Connection Failed");
			e.printStackTrace();
		}
		return con;

	}

}
