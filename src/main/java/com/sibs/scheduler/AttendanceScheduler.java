package com.sibs.scheduler;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.time.Duration;
import java.time.LocalDateTime;

import com.sibs.util.DBConnection;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

@WebListener
public class AttendanceScheduler
implements ServletContextListener {

    @Override
    public void contextInitialized(
            ServletContextEvent sce) {

        startScheduler();
    }

    @Override
    public void contextDestroyed(
            ServletContextEvent sce) {

    }

    private void startScheduler() {

        Thread schedulerThread =
        new Thread(() -> {

            while(true) {

                try {

                    LocalDateTime now =
                    LocalDateTime.now();

                    LocalDateTime nextRun =
                    now.withHour(12)
                       .withMinute(0)
                       .withSecond(0)
                       .withNano(0);

                    if(now.isAfter(nextRun)) {

                        nextRun =
                        nextRun.plusDays(1);
                    }

                    long sleepTime =

                    Duration.between(
                    now,
                    nextRun
                    ).toMillis();

                    System.out.println(
                    "Attendance Scheduler Waiting..."
                    );

                    Thread.sleep(sleepTime);

                    markAbsentStaff();

                } catch(Exception e) {

                    e.printStackTrace();
                }
            }
        });

        schedulerThread.setDaemon(true);
        schedulerThread.start();

        System.out.println(
        "Attendance Scheduler Started"
        );
    }

    private void markAbsentStaff() {

        try {

            Connection con =
            DBConnection.getConnection();

            String sql =

            "INSERT INTO staff_attendance(" +
            "staff_id," +
            "attendance_date," +
            "login_status," +
            "attendance_status," +
            "working_hours," +
            "total_break_seconds" +
            ") " +

            "SELECT " +
            "u.id," +
            "CURDATE()," +
            "'ABSENT'," +
            "'ABSENT'," +
            "0," +
            "0 " +

            "FROM users u " +

            "WHERE u.role='STAFF' " +

            "AND NOT EXISTS(" +

            "SELECT 1 " +
            "FROM staff_attendance sa " +

            "WHERE sa.staff_id=u.id " +

            "AND sa.attendance_date=CURDATE()" +

            ")";

            PreparedStatement ps =
            con.prepareStatement(sql);

            int rows =
            ps.executeUpdate();

            System.out.println(

            "AUTO ABSENT DONE. Rows = "

            + rows

            );

            ps.close();
            con.close();

        } catch(Exception e) {

            e.printStackTrace();
        }
    }
}