package com.sibs.servlet;

import com.sibs.dao.UserDAO;
import com.sibs.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet{

	@Override
	protected void doPost(
	HttpServletRequest req,
	HttpServletResponse resp)

	throws ServletException, IOException {

		String username =
		req.getParameter(
		"username"
		);

		String password =
		req.getParameter(
		"password"
		);

		/* VALIDATION */

		if(
		username == null ||
		username.trim().isEmpty() ||

		password == null ||
		password.trim().isEmpty()
		){

			req.setAttribute(
			"error",
			"Username and Password are required!"
			);

			req.getRequestDispatcher(
			"login.jsp"
			).forward(req, resp);

			return;
		}

		/* LOGIN */

		UserDAO dao =
		new UserDAO();

		User user =
		dao.login(
		username,
		password
		);

		/* SUCCESS */

		if(user != null){

			HttpSession session =
			req.getSession();

			session.setAttribute(
			"user",
			user
			);

			session.setAttribute(
			"username",
			user.getUsername()
			);

			session.setAttribute(
			"role",
			user.getRole()
			);

			/* ADMIN */

			if(
			user.getRole().equals(
			"admin"
			)
			){

				resp.sendRedirect(
				"dashboard.jsp"
				);
			}

			/* STAFF */

			else if(
			user.getRole().equals(
			"staff"
			)
			){

				/* ONLY DASHBOARD */

				resp.sendRedirect(
				"staffDashboard.jsp"
				);
			}

			/* OTHER */

			else{

				resp.sendRedirect(
				"dashboard.jsp"
				);
			}

		}

		/* FAILED LOGIN */

		else{

			req.setAttribute(
			"error",
			"Invalid username or password!"
			);

			req.getRequestDispatcher(
			"login.jsp"
			).forward(req, resp);
		}

	}

}