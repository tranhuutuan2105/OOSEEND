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

import com.example.qrcode.model.AttendanceSession;

@Repository
public class AttendanceSessionDAO {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class AttendanceSessionRowMapper implements RowMapper<AttendanceSession> {
        @Override
        public AttendanceSession mapRow(ResultSet rs, int rowNum) throws SQLException {
            AttendanceSession session = new AttendanceSession();
            session.setId(rs.getLong("id"));
            session.setSessionName(rs.getString("session_name"));
            session.setInstructorId(rs.getString("instructor_id"));
            session.setStartTime(rs.getTimestamp("start_time").toLocalDateTime());
            session.setEndTime(rs.getTimestamp("end_time").toLocalDateTime());
            session.setTotalDuration(rs.getInt("total_duration"));
            session.setSlotDuration(rs.getInt("slot_duration"));
            session.setStatus(rs.getString("status"));
            session.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
            session.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime());
            return session;
        }
    }

    public AttendanceSession createSession(AttendanceSession session) {
        try {
            String sql = "INSERT INTO attendance_sessions (session_name, instructor_id, start_time, end_time, " +
                        "total_duration, slot_duration, status, created_at, updated_at) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

            KeyHolder keyHolder = new GeneratedKeyHolder();
            jdbcTemplate.update(connection -> {
                PreparedStatement ps = connection.prepareStatement(sql, new String[]{"id"});
                ps.setString(1, session.getSessionName());
                ps.setString(2, session.getInstructorId());
                ps.setTimestamp(3, Timestamp.valueOf(session.getStartTime()));
                ps.setTimestamp(4, Timestamp.valueOf(session.getEndTime()));
                ps.setInt(5, session.getTotalDuration());
                ps.setInt(6, session.getSlotDuration());
                ps.setString(7, session.getStatus());
                ps.setTimestamp(8, Timestamp.valueOf(session.getCreatedAt()));
                ps.setTimestamp(9, Timestamp.valueOf(session.getUpdatedAt()));
                return ps;
            }, keyHolder);

            Number key = keyHolder.getKey();
            if (key == null) {
                throw new RuntimeException("Failed to get generated ID for session");
            }

            session.setId(key.longValue());
            return session;

        } catch (Exception e) {
            throw new RuntimeException("Database error creating session: " + e.getMessage(), e);
        }
    }

    public AttendanceSession getSessionById(Long id) {
        String sql = "SELECT * FROM attendance_sessions WHERE id = ?";
        List<AttendanceSession> sessions = jdbcTemplate.query(sql, new AttendanceSessionRowMapper(), id);
        return sessions.isEmpty() ? null : sessions.get(0);
    }

    public List<AttendanceSession> getSessionsByInstructor(String instructorId) {
        String sql = "SELECT * FROM attendance_sessions WHERE instructor_id = ? ORDER BY created_at DESC";
        return jdbcTemplate.query(sql, new AttendanceSessionRowMapper(), instructorId);
    }

    public List<AttendanceSession> getActiveSessions(LocalDateTime now) {
        try {
            // Grace window ±60s to avoid boundary misses due to clock differences
            String sql = "SELECT * FROM attendance_sessions WHERE start_time <= ? AND end_time >= ? ORDER BY start_time DESC";
            Timestamp tsStartBound = Timestamp.valueOf(now.plusSeconds(60));
            Timestamp tsEndBound = Timestamp.valueOf(now.minusSeconds(60));
            return jdbcTemplate.query(sql, new AttendanceSessionRowMapper(), tsStartBound, tsEndBound);
        } catch (Exception e) {
            throw new RuntimeException("Database error in getActiveSessions: " + e.getMessage(), e);
        }
    }

    public void updateSessionStatus(Long sessionId, String status) {
        String sql = "UPDATE attendance_sessions SET status = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql, status, LocalDateTime.now(), sessionId);
    }

    public void deleteSession(Long sessionId) {
        String sql = "DELETE FROM attendance_sessions WHERE id = ?";
        jdbcTemplate.update(sql, sessionId);
    }

    public List<AttendanceSession> getAllSessions() {
        String sql = "SELECT * FROM attendance_sessions ORDER BY created_at DESC";
        return jdbcTemplate.query(sql, new AttendanceSessionRowMapper());
    }

    public List<AttendanceSession> getUpcomingSessions(LocalDateTime now) {
        String sql = "SELECT * FROM attendance_sessions WHERE start_time > ? ORDER BY start_time ASC";
        // Exclude sessions starting within next 60s; they are considered active
        return jdbcTemplate.query(sql, new AttendanceSessionRowMapper(), Timestamp.valueOf(now.plusSeconds(60)));
    }

    public List<AttendanceSession> getCompletedSessions(LocalDateTime now) {
        String sql = "SELECT * FROM attendance_sessions WHERE end_time < ? OR status = 'COMPLETED' ORDER BY end_time DESC";
        // Sessions that ended within last 60s are still considered active
        return jdbcTemplate.query(sql, new AttendanceSessionRowMapper(), Timestamp.valueOf(now.minusSeconds(60)));
    }

    public int markCompletedSessions(LocalDateTime now) {
        String sql = "UPDATE attendance_sessions SET status = 'COMPLETED', updated_at = ? WHERE end_time < ? AND status = 'ACTIVE'";
        Timestamp tsNow = Timestamp.valueOf(now);
        return jdbcTemplate.update(sql, tsNow, tsNow);
    }
}