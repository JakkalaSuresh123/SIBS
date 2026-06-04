package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/markStaffAbsent")
public class MarkStaffAbsentServlet
extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(

	HttpServletRequest request,
	HttpServletResponse response

	) throws ServletException, IOException {

		Connection con = null;
		PreparedStatement ps = null;

		try {

			HttpSession session =
			request.getSession(false);

			if(
			session == null
			||
			session.getAttribute("username")
			== null
			){

				response.getWriter()
				.print("NO_SESSION");

				return;
			}

			String username =

			(String) session.getAttribute(
			"username"
			);

			con =
			DBConnection.getConnection();

			ps =
			con.prepareStatement(

			"INSERT INTO staff_attendance(" +

			"staff_id," +
			"attendance_date," +
			"attendance_status," +
			"login_status," +
			"working_hours," +
			"total_break_seconds" +

			") " +

			"SELECT " +

			"id," +
			"CURDATE()," +
			"'ABSENT'," +
			"'ABSENT'," +
			"0," +
			"0 " +

			"FROM users " +

			"WHERE username=? " +

			"AND NOT EXISTS(" +

				"SELECT id FROM staff_attendance " +

				"WHERE attendance_date=CURDATE() " +

				"AND staff_id = users.id" +

			")"

			);

			ps.setString(1, username);

			int updated =
			ps.executeUpdate();

			response.setContentType(
			"text/plain"
			);

			if(updated > 0){

				response.getWriter()
				.print("ABSENT_INSERTED");

			}
			else{

				response.getWriter()
				.print("ALREADY_EXISTS");

			}

		}
		catch(Exception e){

			e.printStackTrace();

			response.getWriter()
			.print("ERROR");

		}
		finally {

			try{

				if(ps != null){

					ps.close();

				}

			}catch(Exception e){}

			try{

				if(con != null){

					con.close();

				}

			}catch(Exception e){}
		}
	}
}