package com.example.qrcode.dao;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import com.example.qrcode.model.QRCodeSlot;

@Repository
public class QRCodeSlotDAO {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class QRCodeSlotRowMapper implements RowMapper<QRCodeSlot> {
        @Override
        public QRCodeSlot mapRow(ResultSet rs, int rowNum) throws SQLException {
            QRCodeSlot slot = new QRCodeSlot();
            slot.setId(rs.getLong("id"));
            slot.setSessionId(rs.getLong("session_id"));
            slot.setToken(rs.getString("token"));
            slot.setSlotNumber(rs.getInt("slot_number"));
            slot.setStartTime(rs.getTimestamp("start_time").toLocalDateTime());
            slot.setEndTime(rs.getTimestamp("end_time").toLocalDateTime());
            slot.setStatus(rs.getString("status"));
            slot.setMaxStudents(rs.getInt("max_students"));
            slot.setQrCodeUrl(rs.getString("qr_code_url"));
            slot.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
            slot.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime());
            return slot;
        }
    }

    public QRCodeSlot createSlot(QRCodeSlot slot) {
        String sql = "INSERT INTO qr_code_slots (session_id, token, slot_number, start_time, end_time, " +
                    "status, max_students, qr_code_url, created_at, updated_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement ps = connection.prepareStatement(sql, new String[]{"id"});
            ps.setLong(1, slot.getSessionId());
            ps.setString(2, slot.getToken());
            ps.setInt(3, slot.getSlotNumber());
            ps.setTimestamp(4, Timestamp.valueOf(slot.getStartTime()));
            ps.setTimestamp(5, Timestamp.valueOf(slot.getEndTime()));
            ps.setString(6, slot.getStatus());
            ps.setInt(7, slot.getMaxStudents());
            ps.setString(8, slot.getQrCodeUrl());
            ps.setTimestamp(9, Timestamp.valueOf(slot.getCreatedAt()));
            ps.setTimestamp(10, Timestamp.valueOf(slot.getUpdatedAt()));
            return ps;
        }, keyHolder);

        Number key = keyHolder.getKey();
        if (key == null) {
            throw new RuntimeException("Failed to get generated ID for qr_code_slots");
        }

        slot.setId(key.longValue());
        return slot;
    }

    public QRCodeSlot getSlotById(Long id) {
        String sql = "SELECT * FROM qr_code_slots WHERE id = ?";
        List<QRCodeSlot> slots = jdbcTemplate.query(sql, new QRCodeSlotRowMapper(), id);
        return slots.isEmpty() ? null : slots.get(0);
    }

    public QRCodeSlot getSlotByToken(String token) {
        String sql = "SELECT * FROM qr_code_slots WHERE token = ?";
        List<QRCodeSlot> slots = jdbcTemplate.query(sql, new QRCodeSlotRowMapper(), token);
        return slots.isEmpty() ? null : slots.get(0);
    }

    public List<QRCodeSlot> getSlotsBySessionId(Long sessionId) {
        String sql = "SELECT * FROM qr_code_slots WHERE session_id = ? ORDER BY slot_number";
        return jdbcTemplate.query(sql, new QRCodeSlotRowMapper(), sessionId);
    }

    public List<QRCodeSlot> getActiveSlotsBySessionId(Long sessionId) {
        String sql = "SELECT * FROM qr_code_slots WHERE session_id = ? AND status = 'ACTIVE' ORDER BY slot_number";
        return jdbcTemplate.query(sql, new QRCodeSlotRowMapper(), sessionId);
    }

    public void updateSlotStatus(Long slotId, String status) {
        String sql = "UPDATE qr_code_slots SET status = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql, status, LocalDateTime.now(), slotId);
    }

    public void updateSlotStatusByToken(String token, String status) {
        String sql = "UPDATE qr_code_slots SET status = ?, updated_at = ? WHERE token = ?";
        jdbcTemplate.update(sql, status, LocalDateTime.now(), token);
    }

    public List<QRCodeSlot> getExpiredSlots() {
        String sql = "SELECT * FROM qr_code_slots WHERE end_time < ? AND status = 'ACTIVE'";
        return jdbcTemplate.query(sql, new QRCodeSlotRowMapper(), LocalDateTime.now());
    }

    public void deleteSlotsBySessionId(Long sessionId) {
        String sql = "DELETE FROM qr_code_slots WHERE session_id = ?";
        jdbcTemplate.update(sql, sessionId);
    }

    public boolean isTokenValid(String token) {
        String sql = "SELECT COUNT(*) FROM qr_code_slots WHERE token = ? AND status = 'ACTIVE' AND end_time > ?";
        int count = jdbcTemplate.queryForObject(sql, Integer.class, token, LocalDateTime.now());
        return count > 0;
    }

    /**
     * Đếm số lượng sinh viên đã quét mã QR của slot này
     */
    public int getStudentCountBySlotId(Long slotId) {
        String sql = "SELECT COUNT(*) FROM attendance_records WHERE slot_id = ?";
        Number count = jdbcTemplate.queryForObject(sql, Number.class, slotId);
        return count != null ? count.intValue() : 0;
    }

    /**
     * Kiểm tra xem slot có còn chỗ cho sinh viên mới không
     */
    public boolean hasAvailableCapacity(Long slotId) {
        String sql = "SELECT s.max_students, COUNT(ar.id) as current_count " +
                    "FROM qr_code_slots s " +
                    "LEFT JOIN attendance_records ar ON s.id = ar.slot_id " +
                    "WHERE s.id = ? " +
                    "GROUP BY s.id, s.max_students";
        
        try {
            return jdbcTemplate.query(sql, rs -> {
                if (rs.next()) {
                    int maxStudents = rs.getInt("max_students");
                    int currentCount = rs.getInt("current_count");
                    return currentCount < maxStudents;
                }
                return false;
            }, slotId);
        } catch (Exception e) {
            // Nếu có lỗi, trả về false để đảm bảo an toàn
            return false;
        }
    }

    /**
     * Cập nhật trạng thái slot thành FULL khi đã đạt giới hạn sinh viên
     */
    public void updateSlotToFullIfNeeded(Long slotId) {
        String sql = "UPDATE qr_code_slots SET status = 'FULL', updated_at = ? " +
                    "WHERE id = ? AND (SELECT COUNT(*) FROM attendance_records WHERE slot_id = ?) >= max_students";
        jdbcTemplate.update(sql, LocalDateTime.now(), slotId, slotId);
    }
}