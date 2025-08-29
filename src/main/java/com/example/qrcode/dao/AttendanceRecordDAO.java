package com.example.qrcode.dao;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import com.example.qrcode.model.AttendanceRecord;

@Repository
public class AttendanceRecordDAO {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class AttendanceRecordRowMapper implements RowMapper<AttendanceRecord> {
        @Override
        public AttendanceRecord mapRow(ResultSet rs, int rowNum) throws SQLException {
            AttendanceRecord record = new AttendanceRecord();
            record.setId(rs.getLong("id"));
            record.setSessionId(rs.getLong("session_id"));
            record.setSlotId(rs.getLong("slot_id"));
            record.setStudentId(rs.getLong("student_id"));
            record.setStudentName(rs.getString("student_name"));
            record.setStudentIdNumber(rs.getString("student_id_number"));
            record.setAttendanceTime(rs.getTimestamp("attendance_time").toLocalDateTime());
            record.setStatus(rs.getString("status"));
            record.setPhotoUrl(rs.getString("photo_url"));
            record.setDeviceInfo(rs.getString("device_info"));
            record.setIpAddress(rs.getString("ip_address"));
            record.setLocation(rs.getString("location"));
            record.setNotes(rs.getString("notes"));
            record.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
            record.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime());
            return record;
        }
    }

    private static final class AttendanceRecordWithSessionRowMapper implements RowMapper<AttendanceRecord> {
        @Override
        public AttendanceRecord mapRow(ResultSet rs, int rowNum) throws SQLException {
            AttendanceRecord record = new AttendanceRecord();
            record.setId(rs.getLong("id"));
            record.setSessionId(rs.getLong("session_id"));
            record.setSlotId(rs.getLong("slot_id"));
            record.setStudentId(rs.getLong("student_id"));
            record.setStudentName(rs.getString("student_name"));
            record.setStudentIdNumber(rs.getString("student_id_number"));
            record.setAttendanceTime(rs.getTimestamp("attendance_time").toLocalDateTime());
            record.setStatus(rs.getString("status"));
            record.setPhotoUrl(rs.getString("photo_url"));
            record.setDeviceInfo(rs.getString("device_info"));
            record.setIpAddress(rs.getString("ip_address"));
            record.setLocation(rs.getString("location"));
            record.setNotes(rs.getString("notes"));
            record.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
            record.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime());
            
            // Thêm thông tin session vào notes tạm thời để hiển thị
            String sessionName = rs.getString("session_name");
            String instructorId = rs.getString("instructor_id");
            if (sessionName != null && instructorId != null) {
                record.setNotes((record.getNotes() != null ? record.getNotes() + " | " : "") + 
                               "Môn: " + sessionName + " | GV: " + instructorId);
            }
            
            return record;
        }
    }

    public AttendanceRecord createRecord(AttendanceRecord record) {
        String sql = "INSERT INTO attendance_records (session_id, slot_id, student_id, student_name, " +
                    "student_id_number, attendance_time, status, photo_url, device_info, ip_address, " +
                    "location, notes, created_at, updated_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        jdbcTemplate.update(sql,
            record.getSessionId(),
            record.getSlotId(),
            record.getStudentId(),
            record.getStudentName(),
            record.getStudentIdNumber(),
            record.getAttendanceTime(),
            record.getStatus(),
            record.getPhotoUrl(),
            record.getDeviceInfo(),
            record.getIpAddress(),
            record.getLocation(),
            record.getNotes(),
            record.getCreatedAt(),
            record.getUpdatedAt()
        );

        // Get the generated ID
        String idSql = "SELECT LAST_INSERT_ID()";
        Long id = jdbcTemplate.queryForObject(idSql, Long.class);
        record.setId(id);

        return record;
    }

    public AttendanceRecord getRecordById(Long id) {
        String sql = "SELECT * FROM attendance_records WHERE id = ?";
        List<AttendanceRecord> records = jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), id);
        return records.isEmpty() ? null : records.get(0);
    }

    public List<AttendanceRecord> getRecordsBySessionId(Long sessionId) {
        String sql = "SELECT * FROM attendance_records WHERE session_id = ? ORDER BY attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), sessionId);
    }

    public List<AttendanceRecord> getRecordsBySlotId(Long slotId) {
        String sql = "SELECT * FROM attendance_records WHERE slot_id = ? ORDER BY attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), slotId);
    }

    public List<AttendanceRecord> getRecordsByStudentId(Long studentId) {
        String sql = "SELECT * FROM attendance_records WHERE student_id = ? ORDER BY attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), studentId);
    }

    public List<AttendanceRecord> getRecordsByStudentIdAndSessionId(Long studentId, Long sessionId) {
        String sql = "SELECT * FROM attendance_records WHERE student_id = ? AND session_id = ? ORDER BY attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), studentId, sessionId);
    }

    public AttendanceRecord getRecordByStudentAndSlot(Long studentId, Long slotId) {
        String sql = "SELECT * FROM attendance_records WHERE student_id = ? AND slot_id = ?";
        List<AttendanceRecord> records = jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), studentId, slotId);
        return records.isEmpty() ? null : records.get(0);
    }

    public boolean hasStudentAttendedSlot(Long studentId, Long slotId) {
        String sql = "SELECT COUNT(*) FROM attendance_records WHERE student_id = ? AND slot_id = ?";
        Number count = jdbcTemplate.queryForObject(sql, Number.class, studentId, slotId);
        return count != null && count.longValue() > 0;
    }

    public boolean hasStudentAttendedSession(Long studentId, Long sessionId) {
        String sql = "SELECT COUNT(*) FROM attendance_records WHERE student_id = ? AND session_id = ?";
        Number count = jdbcTemplate.queryForObject(sql, Number.class, studentId, sessionId);
        return count != null && count.longValue() > 0;
    }

    public void updateRecord(AttendanceRecord record) {
        String sql = "UPDATE attendance_records SET status = ?, photo_url = ?, device_info = ?, " +
                    "ip_address = ?, location = ?, notes = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql,
            record.getStatus(),
            record.getPhotoUrl(),
            record.getDeviceInfo(),
            record.getIpAddress(),
            record.getLocation(),
            record.getNotes(),
            LocalDateTime.now(),
            record.getId()
        );
    }

    public void updateRecordStatus(Long recordId, String status) {
        String sql = "UPDATE attendance_records SET status = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql, status, LocalDateTime.now(), recordId);
    }

    public void deleteRecord(Long recordId) {
        String sql = "DELETE FROM attendance_records WHERE id = ?";
        jdbcTemplate.update(sql, recordId);
    }

    public List<AttendanceRecord> getRecordsByDateRange(LocalDateTime startDate, LocalDateTime endDate) {
        String sql = "SELECT * FROM attendance_records WHERE attendance_time BETWEEN ? AND ? ORDER BY attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), startDate, endDate);
    }

    public List<AttendanceRecord> getRecordsByStatus(String status) {
        String sql = "SELECT * FROM attendance_records WHERE status = ? ORDER BY attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordRowMapper(), status);
    }

    public int getAttendanceCountBySession(Long sessionId) {
        String sql = "SELECT COUNT(*) FROM attendance_records WHERE session_id = ? AND status = 'PRESENT'";
        Number count = jdbcTemplate.queryForObject(sql, Number.class, sessionId);
        return count != null ? count.intValue() : 0;
    }

    public int getAttendanceCountBySlot(Long slotId) {
        String sql = "SELECT COUNT(*) FROM attendance_records WHERE slot_id = ? AND status = 'PRESENT'";
        Number count = jdbcTemplate.queryForObject(sql, Number.class, slotId);
        return count != null ? count.intValue() : 0;
    }

    public int getTodayAttendanceCount() {
        String sql = "SELECT COUNT(*) FROM attendance_records WHERE DATE(attendance_time) = CURRENT_DATE";
        Number count = jdbcTemplate.queryForObject(sql, Number.class);
        return count != null ? count.intValue() : 0;
    }

    public List<AttendanceRecord> getTodayAttendanceRecords() {
        String sql = "SELECT ar.*, s.session_name, s.instructor_id " +
                    "FROM attendance_records ar " +
                    "LEFT JOIN attendance_sessions s ON ar.session_id = s.id " +
                    "WHERE DATE(ar.attendance_time) = CURRENT_DATE " +
                    "ORDER BY ar.attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordWithSessionRowMapper());
    }

    public List<AttendanceRecord> getAttendanceRecordsByDate(java.time.LocalDate date) {
        String sql = "SELECT ar.*, s.session_name, s.instructor_id " +
                    "FROM attendance_records ar " +
                    "LEFT JOIN attendance_sessions s ON ar.session_id = s.id " +
                    "WHERE DATE(ar.attendance_time) = ? " +
                    "ORDER BY ar.attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordWithSessionRowMapper(), java.sql.Date.valueOf(date));
    }

    public List<AttendanceRecord> getAttendanceRecordsByDateAndSession(java.time.LocalDate date, Long sessionId) {
        String sql = "SELECT ar.*, s.session_name, s.instructor_id " +
                    "FROM attendance_records ar " +
                    "LEFT JOIN attendance_sessions s ON ar.session_id = s.id " +
                    "WHERE DATE(ar.attendance_time) = ? AND ar.session_id = ? " +
                    "ORDER BY ar.attendance_time DESC";
        return jdbcTemplate.query(sql, new AttendanceRecordWithSessionRowMapper(), java.sql.Date.valueOf(date), sessionId);
    }
}