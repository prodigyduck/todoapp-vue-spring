package com.example.todoapp.service;

import com.example.todoapp.dto.TodoResponse;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import jakarta.mail.internet.MimeMessage;
import java.util.List;

@Service
@RequiredArgsConstructor
public class EmailService {

    private static final Logger logger = LoggerFactory.getLogger(EmailService.class);

    private final JavaMailSender mailSender;

    /**
     * Send the provided todo list to the given email address.
     * Builds a simple HTML body listing title, description and status.
     */
    public void sendTodoList(String toEmail, List<TodoResponse> todos) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setTo(toEmail);
            helper.setSubject("Your To-Do List");
            // from will default to configured spring.mail.from if present; set a sensible default
            try {
                helper.setFrom("no-reply@todoapp.local");
            } catch (Exception ignored) {
                // ignore if mail sender does not allow overriding
            }

            StringBuilder html = new StringBuilder();
            html.append("<html><body>");
            html.append("<h3>Your To-Do List</h3>");

            if (todos == null || todos.isEmpty()) {
                html.append("<p>You have no to-do items. Enjoy your free time!</p>");
            } else {
                html.append("<ul>");
                for (TodoResponse t : todos) {
                    String status = Boolean.TRUE.equals(t.getCompleted()) ? "Completed" : "Pending";
                    html.append("<li>");
                    html.append("<strong>").append(escapeHtml(t.getTitle())).append("</strong>");
                    html.append(" — <em>").append(status).append("</em>");
                    if (t.getNotes() != null && !t.getNotes().isEmpty()) {
                        html.append("<div style=\"margin-left:0.5rem;color:#444;\">")
                                .append(escapeHtml(t.getNotes()))
                                .append("</div>");
                    }
                    html.append("</li>");
                }
                html.append("</ul>");
            }

            html.append("</body></html>");

            helper.setText(html.toString(), true);

            mailSender.send(message);
            logger.info("Sent todo list email to {} ({} items)", toEmail, todos == null ? 0 : todos.size());
        } catch (Exception e) {
            logger.error("Failed to send todo list email to {}", toEmail, e);
            throw new RuntimeException("Failed to send email", e);
        }
    }

    // Very small HTML escaper to avoid breaking the email content.
    private String escapeHtml(String in) {
        if (in == null) return "";
        return in.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}
