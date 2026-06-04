package com.sibs.servlet;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Base64;

@WebServlet("/createOrder")
public class CreateOrderServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String key = "rzp_test_SfgJ4HJXuXDWqy"; // your key
        String secret = "INWHXnUaPSn1FHUccL600axK";          // your secret

        int amount = Integer.parseInt(request.getParameter("amount")) * 100;

        URL url = new URL("https://api.razorpay.com/v1/orders");
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();

        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");

        // 🔐 Auth
        String auth = key + ":" + secret;
        String encodedAuth = Base64.getEncoder().encodeToString(auth.getBytes());
        conn.setRequestProperty("Authorization", "Basic " + encodedAuth);

        conn.setDoOutput(true);

        String jsonInput = "{ \"amount\": " + amount + ", \"currency\": \"INR\" }";

        OutputStream os = conn.getOutputStream();
        os.write(jsonInput.getBytes());
        os.flush();
        os.close();

        BufferedReader br = new BufferedReader(
                new InputStreamReader(conn.getInputStream()));

        String output, result = "";
        while ((output = br.readLine()) != null) {
            result += output;
        }

        response.setContentType("application/json");
        response.getWriter().write(result);
    }
}