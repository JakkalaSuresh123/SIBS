package com.sibs.socket;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import jakarta.websocket.OnClose;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.ServerEndpoint;

import org.json.JSONObject;

import com.sibs.util.DBConnection;

@ServerEndpoint("/supportChat")
public class SupportChatSocket {

    // SESSION → ORDER
    private static final Map<Session,String>
    sessionOrderMap =
    new ConcurrentHashMap<>();

    // SESSION → ROLE
    private static final Map<Session,String>
    sessionRoleMap =
    new ConcurrentHashMap<>();

    // ─────────────────────────────────────────
    // OPEN
    // ─────────────────────────────────────────
    @OnOpen
    public void onOpen(Session session){

        Map<String,List<String>> params =
        session.getRequestParameterMap();

        String orderId = "";

        if(
        params.containsKey("order_id")
        &&
        !params.get("order_id").isEmpty()
        ){

            orderId =
            params.get("order_id")
            .get(0)
            .replaceAll("[^0-9]","");
        }

        // DEFAULT ROLE
        String role = "CUSTOMER";

        if(
        params.containsKey("role")
        &&
        !params.get("role").isEmpty()
        ){

            String r =
            params.get("role").get(0);

            if(
            "STAFF"
            .equalsIgnoreCase(r)
            ){
                role = "STAFF";
            }
        }

        sessionOrderMap.put(
        session,
        orderId
        );

        sessionRoleMap.put(
        session,
        role
        );

        System.out.println(

        "[WS OPEN] role="

        + role +

        " order=" +

        orderId +

        " total=" +

        sessionOrderMap.size()

        );
    }

    // ─────────────────────────────────────────
    // CLOSE
    // ─────────────────────────────────────────
    @OnClose
    public void onClose(Session session){

        sessionOrderMap.remove(session);

        sessionRoleMap.remove(session);

        System.out.println(

        "[WS CLOSE] total="

        + sessionOrderMap.size()

        );
    }

    // ─────────────────────────────────────────
    // MESSAGE
    // ─────────────────────────────────────────
    @OnMessage
    public void onMessage(

    String rawMessage,
    Session sender

    ) throws IOException {

        System.out.println(

        "[WS MSG] "

        + rawMessage

        );

        try{

            JSONObject json =
            new JSONObject(rawMessage);

            String orderId =
            json.getString("order_id");

            String senderType =
            json.getString("sender");

            String msgText =
            json.getString("message");

            // SAFE VALUES
            String safeOrderId =
            orderId.replaceAll(
            "[^0-9]",
            ""
            );

            String safeSender =
            senderType.replaceAll(
            "[^A-Z_]",
            ""
            );

            String safeMsg =
            escapeHtml(msgText);

            // OPTIONAL
            String ticketIdRaw =
            json.optString(
            "ticket_id",
            ""
            );

            String safeTicketId =
            ticketIdRaw.replaceAll(
            "[^0-9]",
            ""
            );

            // SAVE MESSAGE
            persistMessage(

            safeOrderId,
            safeSender,
            safeMsg,
            safeTicketId

            );

            // LOOP SESSIONS
            for(

            Map.Entry<Session,String> entry
            :
            sessionOrderMap.entrySet()

            ){

                Session s =
                entry.getKey();

                String sOrderId =
                entry.getValue();

                String sRole =
                sessionRoleMap
                .getOrDefault(
                s,
                "CUSTOMER"
                );

                if(!s.isOpen()){
                    continue;
                }

                boolean isStaffSession =

                "STAFF".equals(sRole);

                boolean isSameOrderCustomer =

                sOrderId.equals(
                safeOrderId
                )
                &&
                !isStaffSession;

                // CUSTOMER → STAFF
                if(
                "CUSTOMER"
                .equals(safeSender)
                ){

                    if(
                    isStaffSession
                    ||
                    isSameOrderCustomer
                    ){

                        s.getBasicRemote()
                        .sendText(rawMessage);
                    }
                }

                // STAFF / SYSTEM → CUSTOMER
                else if(

                "STAFF".equals(safeSender)

                ||

                "SYSTEM".equals(safeSender)

                ){

                    // SEND CUSTOMER
                    if(
                    isSameOrderCustomer
                    ){

                        s.getBasicRemote()
                        .sendText(rawMessage);
                    }

                    // ECHO STAFF
                    if(
                    s.equals(sender)
                    ){

                        s.getBasicRemote()
                        .sendText(rawMessage);
                    }
                }
            }

        }catch(Exception e){

            System.out.println(

            "[WS ERROR] "

            + e.getMessage()

            );

            e.printStackTrace();
        }
    }

    // ─────────────────────────────────────────
    // SAVE DB
    // ─────────────────────────────────────────
    private void persistMessage(

    String orderId,
    String sender,
    String message,
    String ticketId

    ){

        try(

        Connection con =
        DBConnection.getConnection()

        ){

            String sql;

            if(ticketId.isEmpty()){

                sql =

                "INSERT INTO ticket_messages " +

                "(ticket_id,sender,message) " +

                "VALUES(NULL,?,?)";

            }else{

                sql =

                "INSERT INTO ticket_messages " +

                "(ticket_id,sender,message) " +

                "VALUES(?,?,?)";
            }

            PreparedStatement ps =
            con.prepareStatement(sql);

            if(ticketId.isEmpty()){

                ps.setString(1, sender);

                ps.setString(2, message);

            }else{

                ps.setString(1, ticketId);

                ps.setString(2, sender);

                ps.setString(3, message);
            }

            int rows =
            ps.executeUpdate();

            System.out.println(

            "[WS DB] inserted "

            + rows +

            " sender=" +

            sender +

            " order=" +

            orderId

            );

        }catch(Exception e){

            System.out.println(

            "[WS DB ERROR] "

            + e.getMessage()

            );

            e.printStackTrace();
        }
    }

    // ─────────────────────────────────────────
    // ESCAPE HTML
    // ─────────────────────────────────────────
    private String escapeHtml(String raw){

        if(raw == null){
            return "";
        }

        return raw

        .replace("&","&amp;")

        .replace("<","&lt;")

        .replace(">","&gt;")

        .replace("\"","&quot;")

        .replace("'","&#x27;");
    }
    
    public static void broadcastSystemMessage(

    		String orderId,
    		String message

    		){

    		    try{

    		        JSONObject json =
    		        new JSONObject();

    		        json.put(
    		        "order_id",
    		        orderId
    		        );

    		        json.put(
    		        "sender",
    		        "SYSTEM"
    		        );

    		        json.put(
    		        "message",
    		        message
    		        );

    		        String payload =
    		        json.toString();

    		        for(

    		        Map.Entry<Session,String> entry
    		        :
    		        sessionOrderMap.entrySet()

    		        ){

    		            Session s =
    		            entry.getKey();

    		            String sOrderId =
    		            entry.getValue();

    		            String role =
    		            sessionRoleMap
    		            .getOrDefault(
    		            s,
    		            "CUSTOMER"
    		            );

    		            boolean isCustomer =

    		            !"STAFF"
    		            .equals(role);

    		            if(

    		            s.isOpen()

    		            &&

    		            isCustomer

    		            &&

    		            sOrderId.equals(orderId)

    		            ){

    		                s.getBasicRemote()
    		                .sendText(payload);
    		            }
    		        }

    		        System.out.println(

    		        "[WS SYSTEM] "

    		        + payload

    		        );

    		    }catch(Exception e){

    		        e.printStackTrace();
    		    }
    		}
}