package com.sibs.util;
import java.util.Properties;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
 

public class EmailUtil {
	
	public static void sendEmail(String toEmail, String subject, String body) {
		// 1. SMTP Server Settings
		final String fromEmail = "jakkalasuresh13@gmail.com"; // Your Gmail
		final String appPassword = "vpzm zswi boso gnxp"; // Your 16-character App Password
 
		Properties props = new Properties();
		props.put("mail.smtp.host", "smtp.gmail.com");
		props.put("mail.smtp.port", "587");
		props.put("mail.smtp.auth", "true");
		props.put("mail.smtp.starttls.enable", "true"); // Secure connection
 
		// 2. Authenticate
		Session session = Session.getInstance(props, new Authenticator() {
			@Override
			protected PasswordAuthentication getPasswordAuthentication() {
				return new PasswordAuthentication(fromEmail, appPassword);
			}
		});
 
		// 3. Build and Send
		try {
			MimeMessage message = new MimeMessage(session);
			message.setFrom(new InternetAddress(fromEmail));
			message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
			message.setSubject(subject);
			message.setText(body);
 
			Transport.send(message);
			System.out.println("Email sent successfully to: " + toEmail);
		} catch (MessagingException e) {
			System.err.println("Failed to send email: " + e.getMessage());
			e.printStackTrace();
		}
	}

}
