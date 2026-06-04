package com.sibs.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.sibs.util.DBConnection;

@WebServlet("/AttendanceServlet")
public class AttendanceServlet extends HttpServlet {

    protected void doGet(
        HttpServletRequest request,
        HttpServletResponse response
    ) throws ServletException, IOException {

        HttpSession session =
        request.getSession();

        String username =
        (String)session.getAttribute("username");

        System.out.println(
            "SESSION USERNAME = " + username
        );

        String action =
        request.getParameter("action");

        Connection con = null;

        try{

            con =
            DBConnection.getConnection();

            // =========================
            // GET STAFF ID
            // =========================

            PreparedStatement getUser =
            con.prepareStatement(

            "SELECT id FROM users WHERE username=?"

            );

            getUser.setString(1, username);

            ResultSet userRs =
            getUser.executeQuery();

            int staffId = 0;

            if(userRs.next()){

                staffId =
                userRs.getInt("id");

                System.out.println(
                    "STAFF ID = " + staffId
                );
            }
            
         // =========================
         // AUTO PUNCH OUT - 7 PM
         // =========================

         LocalTime currentTime =
         LocalTime.now();

         if(currentTime.getHour() >= 19){

             PreparedStatement autoOut =
             con.prepareStatement(

             "UPDATE staff_attendance " +
             "SET punch_out=? " +
             "WHERE staff_id=? " +
             "AND attendance_date=CURDATE() " +
             "AND punch_in IS NOT NULL " +
             "AND punch_out IS NULL"

             );

             autoOut.setTimestamp(

                 1,

                 Timestamp.valueOf(
                     LocalDate.now()
                     .atTime(19,0)
                 )
             );

             autoOut.setInt(
                 2,
                 staffId
             );

             autoOut.executeUpdate();
             
             PreparedStatement calcPs =
            		 con.prepareStatement(

            		 "SELECT punch_in,punch_out,total_break_seconds " +
            		 "FROM staff_attendance " +
            		 "WHERE staff_id=? " +
            		 "AND attendance_date=CURDATE()"

            		 );

            		 calcPs.setInt(1, staffId);

            		 ResultSet calcRs =
            		 calcPs.executeQuery();

            		 if(calcRs.next()){

            		     Timestamp in =
            		     calcRs.getTimestamp("punch_in");

            		     Timestamp out =
            		     calcRs.getTimestamp("punch_out");

            		     int breakSeconds =
            		     calcRs.getInt("total_break_seconds");

            		     if(in != null && out != null){

            		         long diff =
            		         (out.getTime() - in.getTime()) / 1000;

            		         diff = diff - breakSeconds;

            		         double workingHours =
            		         diff / 3600.0;

            		         String attendanceStatus =
            		         "ABSENT";

            		         if(workingHours >= 6){

            		             attendanceStatus =
            		             "PRESENT";

            		         }else if(workingHours >= 4){

            		             attendanceStatus =
            		             "HALF_DAY";
            		         }

            		         PreparedStatement updateStatus =
            		         con.prepareStatement(

            		         "UPDATE staff_attendance " +
            		         "SET working_hours=?, " +
            		         "attendance_status=? " +
            		         "WHERE staff_id=? " +
            		         "AND attendance_date=CURDATE()"

            		         );

            		         updateStatus.setDouble(
            		             1,
            		             workingHours
            		         );

            		         updateStatus.setString(
            		             2,
            		             attendanceStatus
            		         );

            		         updateStatus.setInt(
            		             3,
            		             staffId
            		         );

            		         updateStatus.executeUpdate();
            		     }
            		 }
         }
         
      // =========================
      // AUTO ABSENT - 12 PM
      // =========================

//         if(currentTime.getHour() >= 12 &&
//        		   action == null) {
//
//          PreparedStatement absentPs =
//          con.prepareStatement(
//
//          "INSERT INTO staff_attendance(" +
//          "staff_id," +
//          "attendance_date," +
//          "login_status," +
//          "attendance_status," +
//          "working_hours," +
//          "total_break_seconds" +
//          ") " +
//
//          "SELECT ?,CURDATE()," +
//          "'ABSENT'," +
//          "'ABSENT'," +
//          "0," +
//          "0 " +
//
//          "WHERE NOT EXISTS(" +
//
//          "SELECT 1 FROM staff_attendance " +
//
//          "WHERE staff_id=? " +
//
//          "AND attendance_date=CURDATE()" +
//
//          ")"
//
//          );
//
//          absentPs.setInt(
//              1,
//              staffId
//          );
//
//          absentPs.setInt(
//              2,
//              staffId
//          );
//
//          absentPs.executeUpdate();
//      }

            // =========================
            // PUNCH IN
            // =========================

            if(action.equals("punchIn")){

                LocalTime nowTime =
                LocalTime.now();
                
                if(nowTime.isAfter(
                	    LocalTime.of(12,0)
                	)){

                	    response.sendRedirect(
                	        "staffDashboard.jsp"
                	    );

                	    return;
                	}

                String loginStatus =
                "ON_TIME";

                if(nowTime.isAfter(
                    LocalTime.of(10,15)
                )){
                    loginStatus = "LATE";
                }

                PreparedStatement ps =
                con.prepareStatement(

                "INSERT INTO staff_attendance(" +
                "staff_id," +
                "attendance_date," +
                "punch_in," +
                "login_status," +
                "attendance_status," +
                "working_hours," +
                "total_break_seconds" +
                ") VALUES(?,?,?,?,?,?,?)"

                );

                ps.setInt(1, staffId);

                ps.setDate(
                    2,
                    java.sql.Date.valueOf(
                        LocalDate.now()
                    )
                );

                ps.setTimestamp(
                    3,
                    Timestamp.valueOf(
                        LocalDateTime.now()
                    )
                );

                ps.setString(4, loginStatus);

                ps.setString(5, "WORKING");

                ps.setDouble(6, 0);

                ps.setInt(7, 0);

                ps.executeUpdate();

                // =========================
                // CHECK-IN NOTIFICATION
                // =========================

                PreparedStatement notifyPs =
                con.prepareStatement(

                "INSERT INTO notifications(user_id,message) VALUES(?,?)"

                );

                notifyPs.setInt(1, staffId);

                notifyPs.setString(2,

                "✅ Check-In Successful at "

                +

                new java.text.SimpleDateFormat("hh:mm a")
                .format(new java.util.Date())

                );

                notifyPs.executeUpdate();

                // =========================
                // LATE ATTENDANCE ALERT
                // =========================

                if(loginStatus.equals("LATE")){

                    PreparedStatement latePs =
                    con.prepareStatement(

                    "INSERT INTO notifications(user_id,message) VALUES(?,?)"

                    );

                    latePs.setInt(1, staffId);

                    latePs.setString(2,

                    "⚠ Late Attendance Alert"

                    );

                    latePs.executeUpdate();
                }
            }

            // =========================
            // BREAK IN
            // =========================

            else if(action.equals("breakIn")){

                PreparedStatement ps =
                con.prepareStatement(

                "UPDATE staff_attendance " +
                "SET break_start=? " +
                "WHERE staff_id=? " +
                "AND attendance_date=CURDATE()"

                );

                ps.setTimestamp(
                    1,
                    Timestamp.valueOf(
                        LocalDateTime.now()
                    )
                );

                ps.setInt(2, staffId);

                ps.executeUpdate();

                // =========================
                // BREAK STARTED NOTIFICATION
                // =========================

                PreparedStatement notifyPs =
                con.prepareStatement(

                "INSERT INTO notifications(user_id,message) VALUES(?,?)"

                );

                notifyPs.setInt(1, staffId);

                notifyPs.setString(2,

                "☕ Break Started at "

                +

                new java.text.SimpleDateFormat("hh:mm a")
                .format(new java.util.Date())

                );

                notifyPs.executeUpdate();
            }

            // =========================
            // BREAK OUT
            // =========================

            else if(action.equals("breakOut")){

                PreparedStatement getPs =
                con.prepareStatement(

                "SELECT break_start,total_break_seconds " +
                "FROM staff_attendance " +
                "WHERE staff_id=? " +
                "AND attendance_date=CURDATE()"

                );

                getPs.setInt(1, staffId);

                ResultSet rs =
                getPs.executeQuery();

                if(rs.next()){

                    Timestamp breakStart =
                    rs.getTimestamp("break_start");

                    int oldSeconds =
                    rs.getInt("total_break_seconds");

                    if(breakStart != null){

                        long diff =
                        (
                        System.currentTimeMillis()
                        -
                        breakStart.getTime()
                        ) / 1000;

                        int totalSeconds =
                        oldSeconds + (int)diff;

                        PreparedStatement updatePs =
                        con.prepareStatement(

                        "UPDATE staff_attendance " +
                        "SET total_break_seconds=?," +
                        "break_start=NULL " +
                        "WHERE staff_id=? " +
                        "AND attendance_date=CURDATE()"

                        );

                        updatePs.setInt(
                            1,
                            totalSeconds
                        );

                        updatePs.setInt(
                            2,
                            staffId
                        );

                        updatePs.executeUpdate();

                        // =========================
                        // BREAK ENDED NOTIFICATION
                        // =========================

                        PreparedStatement notifyPs =
                        con.prepareStatement(

                        "INSERT INTO notifications(user_id,message) VALUES(?,?)"

                        );

                        notifyPs.setInt(1, staffId);

                        notifyPs.setString(2,

                        "▶ Break Ended at "

                        +

                        new java.text.SimpleDateFormat("hh:mm a")
                        .format(new java.util.Date())

                        );

                        notifyPs.executeUpdate();
                    }
                }
            }

            // =========================
            // PUNCH OUT
            // =========================

            else if(action.equals("punchOut")){

                Timestamp outTime =
                Timestamp.valueOf(
                    LocalDateTime.now()
                );

                PreparedStatement updateOut =
                con.prepareStatement(

                "UPDATE staff_attendance " +
                "SET punch_out=? " +
                "WHERE staff_id=? " +
                "AND attendance_date=CURDATE()"

                );

                updateOut.setTimestamp(
                    1,
                    outTime
                );

                updateOut.setInt(
                    2,
                    staffId
                );

                updateOut.executeUpdate();

                PreparedStatement psGet =
                con.prepareStatement(

                "SELECT punch_in,punch_out,total_break_seconds " +
                "FROM staff_attendance " +
                "WHERE staff_id=? " +
                "AND attendance_date=CURDATE()"

                );

                psGet.setInt(1, staffId);

                ResultSet rs =
                psGet.executeQuery();

                if(rs.next()){

                    Timestamp in =
                    rs.getTimestamp("punch_in");

                    Timestamp out =
                    rs.getTimestamp("punch_out");

                    int breakSeconds =
                    rs.getInt(
                        "total_break_seconds"
                    );

                    long diff =
                    (
                    out.getTime()
                    -
                    in.getTime()
                    ) / 1000;

                    diff =
                    diff - breakSeconds;

                    double workingHours =
                    diff / 3600.0;

                    String attendanceStatus =
                    "ABSENT";

                    if(workingHours >= 6){

                        attendanceStatus =
                        "PRESENT";
                    }
                    else if(workingHours >= 4){

                        attendanceStatus =
                        "HALF_DAY";
                    }

                    PreparedStatement finalPs =
                    con.prepareStatement(

                    "UPDATE staff_attendance " +
                    "SET working_hours=?," +
                    "attendance_status=? " +
                    "WHERE staff_id=? " +
                    "AND attendance_date=CURDATE()"

                    );

                    finalPs.setDouble(
                        1,
                        workingHours
                    );

                    finalPs.setString(
                        2,
                        attendanceStatus
                    );

                    finalPs.setInt(
                        3,
                        staffId
                    );

                    finalPs.executeUpdate();

                    // =========================
                    // CHECK-OUT NOTIFICATION
                    // =========================

                    PreparedStatement notifyPs =
                    con.prepareStatement(

                    "INSERT INTO notifications(user_id,message) VALUES(?,?)"

                    );

                    notifyPs.setInt(1, staffId);

                    notifyPs.setString(2,

                    "🔴 Check-Out Successful at "

                    +

                    new java.text.SimpleDateFormat("hh:mm a")
                    .format(new java.util.Date())

                    );

                    notifyPs.executeUpdate();
                }
            }

        }catch(Exception e){

            e.printStackTrace();
        }

        response.sendRedirect(
            "staffDashboard.jsp"
        );
    }
}