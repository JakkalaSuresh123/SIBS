package com.sibs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalTime;

import com.sibs.util.DBConnection;

public class AttendanceDAO {

    /* PUNCH IN */

    public void punchIn(int staffId){

        try{

            Connection con =
            DBConnection.getConnection();

            /* ALREADY PUNCHED IN ? */

            PreparedStatement check =
            con.prepareStatement(

            "SELECT * FROM " +

            "staff_attendance " +

            "WHERE staff_id=? " +

            "AND attendance_date=CURDATE()"

            );

            check.setInt(1,staffId);

            ResultSet crs =
            check.executeQuery();

            if(crs.next()){

                return;
            }

            /* LOGIN STATUS */

            LocalTime graceTime =
            LocalTime.of(10,15);

            LocalTime now =
            LocalTime.now();

            String loginStatus =
            "ON_TIME";

            if(now.isAfter(graceTime)){

                loginStatus = "LATE";
            }

            /* INSERT ATTENDANCE */

            PreparedStatement ps =
            con.prepareStatement(

            "INSERT INTO staff_attendance(" +

            "staff_id," +

            "attendance_date," +

            "punch_in," +

            "login_status" +

            ") " +

            "VALUES(" +

            "?," +

            "CURDATE()," +

            "NOW()," +

            "?" +

            ")"

            );

            ps.setInt(1,staffId);

            ps.setString(2,loginStatus);

            ps.executeUpdate();

        }
        catch(Exception e){

            e.printStackTrace();
        }
    }

    /* BREAK IN */

    public void breakIn(int staffId){

        try{

            Connection con =
            DBConnection.getConnection();

            PreparedStatement ps =
            con.prepareStatement(

            "UPDATE staff_attendance " +

            "SET break_start=NOW() " +

            "WHERE staff_id=? " +

            "AND attendance_date=CURDATE()"

            );

            ps.setInt(1,staffId);

            ps.executeUpdate();

        }
        catch(Exception e){

            e.printStackTrace();
        }
    }

    /* BREAK OUT */

    public void breakOut(int staffId){

        try{

            Connection con =
            DBConnection.getConnection();

            PreparedStatement ps =
            con.prepareStatement(

            "SELECT * FROM " +

            "staff_attendance " +

            "WHERE staff_id=? " +

            "AND attendance_date=CURDATE()"

            );

            ps.setInt(1,staffId);

            ResultSet rs =
            ps.executeQuery();

            if(rs.next()){

                Timestamp breakStart =
                rs.getTimestamp(
                "break_start"
                );

                /* NO ACTIVE BREAK */

                if(breakStart == null){

                    return;
                }

                int oldBreak =
                rs.getInt(
                "total_break_seconds"
                );

                long diff =

                (
                System.currentTimeMillis()

                -

                breakStart.getTime()

                ) / 1000;

                int total =
                oldBreak + (int)diff;

                PreparedStatement ups =
                con.prepareStatement(

                "UPDATE staff_attendance " +

                "SET " +

                "total_break_seconds=?," +

                "break_start=NULL " +

                "WHERE id=?"

                );

                ups.setInt(1,total);

                ups.setInt(
                2,
                rs.getInt("id")
                );

                ups.executeUpdate();
            }

        }
        catch(Exception e){

            e.printStackTrace();
        }
    }

    /* PUNCH OUT */

    public void punchOut(int staffId){

        try{

            Connection con =
            DBConnection.getConnection();

            PreparedStatement ps =
            con.prepareStatement(

            "SELECT * FROM " +

            "staff_attendance " +

            "WHERE staff_id=? " +

            "AND attendance_date=CURDATE()"

            );

            ps.setInt(1,staffId);

            ResultSet rs =
            ps.executeQuery();

            if(rs.next()){

                Timestamp in =
                rs.getTimestamp(
                "punch_in"
                );

                int breakSec =
                rs.getInt(
                "total_break_seconds"
                );

                long totalSec =

                (
                System.currentTimeMillis()

                -

                in.getTime()

                ) / 1000

                -

                breakSec;

                double hours =
                totalSec / 3600.0;

                String attendance =
                "ABSENT";

                if(hours >= 6){

                    attendance =
                    "FULL_DAY";
                }

                else if(hours >= 4){

                    attendance =
                    "HALF_DAY";
                }

                PreparedStatement ups =
                con.prepareStatement(

                "UPDATE staff_attendance " +

                "SET " +

                "punch_out=NOW()," +

                "working_hours=?," +

                "attendance_status=? " +

                "WHERE id=?"

                );

                ups.setDouble(
                1,
                hours
                );

                ups.setString(
                2,
                attendance
                );

                ups.setInt(
                3,
                rs.getInt("id")
                );

                ups.executeUpdate();
            }

        }
        catch(Exception e){

            e.printStackTrace();
        }
    }
}