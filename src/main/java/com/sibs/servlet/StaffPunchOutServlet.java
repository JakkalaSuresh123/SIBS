package com.sibs.servlet;

import java.io.IOException;

import com.sibs.dao.AttendanceDAO;
import com.sibs.model.User;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/staffPunchOut")
public class StaffPunchOutServlet
extends HttpServlet{

    protected void doGet(
    HttpServletRequest req,
    HttpServletResponse resp)

    throws IOException{

        HttpSession session =
        req.getSession(false);

        if(session != null){

            User user =
            (User)session.getAttribute(
            "user"
            );

            if(user != null){

                AttendanceDAO dao =
                new AttendanceDAO();

                dao.punchOut(
                user.getId()
                );
            }
        }
    }
}