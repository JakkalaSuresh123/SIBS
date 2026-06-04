package com.sibs.util;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class PasswordUtil {
	
	public static String hashPassword(String password)
	{
		try {
			MessageDigest md= MessageDigest.getInstance("MD5");
			byte[] hashByte=md.digest(password.getBytes());
			StringBuilder sb=new StringBuilder();
			
			for(byte b:hashByte)
			{
				sb.append(String.format("%02x", b));
				
			}
			return sb.toString();
		} catch (NoSuchAlgorithmException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
			return null;
		}
		
	}

}  