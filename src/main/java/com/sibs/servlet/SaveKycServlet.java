package com.sibs.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;

import com.sibs.dao.DeliveryBoyDAO;

@WebServlet("/saveKyc")
@MultipartConfig
public class SaveKycServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        try{

            int id = Integer.parseInt(
                request.getParameter("deliveryBoyId")
            );

            String aadhaar =
                request.getParameter("aadhaar");

            String pan =
                request.getParameter("pan");

            String bankName =
                request.getParameter("bankName");

            String accountHolder =
                request.getParameter("accountHolder");

            String accountNumber =
                request.getParameter("accountNumber");

            String ifsc =
                request.getParameter("ifsc");

            // FILES

            Part aadhaarFrontPart =
                request.getPart("aadhaarFront");

            Part aadhaarBackPart =
                request.getPart("aadhaarBack");

            Part panPart =
                request.getPart("panImage");

            Part licenseFrontPart =
                request.getPart("licenseFront");

            Part licenseBackPart =
                request.getPart("licenseBack");

            Part photoPart =
                request.getPart("photo");

            // FILE NAMES

            String aadhaarFront =
                aadhaarFrontPart.getSubmittedFileName();

            String aadhaarBack =
                aadhaarBackPart.getSubmittedFileName();

            String panImage =
                panPart.getSubmittedFileName();

            String licenseFront =
                licenseFrontPart.getSubmittedFileName();

            String licenseBack =
                licenseBackPart.getSubmittedFileName();

            String photoName =
                photoPart.getSubmittedFileName();

            // SAVE PATH

            String uploadPath =
                getServletContext()
                .getRealPath("/kyc");

            File uploadDir =
                new File(uploadPath);

            if(!uploadDir.exists()){
                uploadDir.mkdir();
            }

            // SAVE FILES

            aadhaarFrontPart.write(
                uploadPath + "/" + aadhaarFront
            );

            aadhaarBackPart.write(
                uploadPath + "/" + aadhaarBack
            );

            panPart.write(
                uploadPath + "/" + panImage
            );

            licenseFrontPart.write(
                uploadPath + "/" + licenseFront
            );

            licenseBackPart.write(
                uploadPath + "/" + licenseBack
            );

            photoPart.write(
                uploadPath + "/" + photoName
            );

            // DAO

            DeliveryBoyDAO dao =
                new DeliveryBoyDAO();

            dao.updateKyc(
                id,
                aadhaar,
                pan,
                bankName,
                accountHolder,
                accountNumber,
                ifsc,
                aadhaarFront,
                aadhaarBack,
                panImage,
                licenseFront,
                licenseBack,
                photoName
            );

            // REDIRECT

            response.sendRedirect(
                "deliveryKyc.jsp?id="
                + id
                + "&status=pending"
            );

        }catch(Exception e){
            e.printStackTrace();
        }
    }
}