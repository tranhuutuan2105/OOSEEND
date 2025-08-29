package com.example.qrcode.dao;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import com.example.qrcode.model.Student;

@Repository
public class StudentDAO {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final class StudentRowMapper implements RowMapper<Student> {
        @Override
        public Student mapRow(ResultSet rs, int rowNum) throws SQLException {
            Student student = new Student();
            student.setId(rs.getLong("id"));
            student.setStudentId(rs.getString("student_id"));
            student.setFullName(rs.getString("full_name"));
            student.setEmail(rs.getString("email"));
            student.setPhone(rs.getString("phone"));
            student.setClassName(rs.getString("class_name"));
            student.setMajor(rs.getString("major"));
            student.setStatus(rs.getString("status"));
            student.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
            student.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime());
            return student;
        }
    }

    public Student createStudent(Student student) {
        String sql = "INSERT INTO students (student_id, full_name, email, phone, class_name, major, status, created_at, updated_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

        jdbcTemplate.update(sql,
            student.getStudentId(),
            student.getFullName() != null ? student.getFullName() : "",
            student.getEmail() != null ? student.getEmail() : "",
            student.getPhone() != null ? student.getPhone() : "",
            student.getClassName() != null ? student.getClassName() : "",
            student.getMajor() != null ? student.getMajor() : "",
            student.getStatus(),
            student.getCreatedAt(),
            student.getUpdatedAt()
        );

        // Get the generated ID
        String idSql = "SELECT LAST_INSERT_ID()";
        Long id = jdbcTemplate.queryForObject(idSql, Long.class);
        student.setId(id);

        return student;
    }

    public Student getStudentById(Long id) {
        String sql = "SELECT * FROM students WHERE id = ?";
        List<Student> students = jdbcTemplate.query(sql, new StudentRowMapper(), id);
        return students.isEmpty() ? null : students.get(0);
    }

    public Student getStudentByStudentId(String studentId) {
        String sql = "SELECT * FROM students WHERE student_id = ?";
        List<Student> students = jdbcTemplate.query(sql, new StudentRowMapper(), studentId);
        return students.isEmpty() ? null : students.get(0);
    }

    public Student getStudentByEmail(String email) {
        String sql = "SELECT * FROM students WHERE email = ?";
        List<Student> students = jdbcTemplate.query(sql, new StudentRowMapper(), email);
        return students.isEmpty() ? null : students.get(0);
    }

    public List<Student> getStudentsByClassName(String className) {
        String sql = "SELECT * FROM students WHERE class_name = ? AND status = 'ACTIVE' ORDER BY full_name";
        return jdbcTemplate.query(sql, new StudentRowMapper(), className);
    }

    public List<Student> getStudentsByMajor(String major) {
        String sql = "SELECT * FROM students WHERE major = ? AND status = 'ACTIVE' ORDER BY full_name";
        return jdbcTemplate.query(sql, new StudentRowMapper(), major);
    }

    public List<Student> getAllActiveStudents() {
        String sql = "SELECT * FROM students WHERE status = 'ACTIVE' ORDER BY full_name";
        return jdbcTemplate.query(sql, new StudentRowMapper());
    }

    public void updateStudent(Student student) {
        String sql = "UPDATE students SET full_name = ?, email = ?, phone = ?, class_name = ?, " +
                    "major = ?, status = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql,
            student.getFullName(),
            student.getEmail(),
            student.getPhone(),
            student.getClassName(),
            student.getMajor(),
            student.getStatus(),
            LocalDateTime.now(),
            student.getId()
        );
    }

    public void updateStudentStatus(Long studentId, String status) {
        String sql = "UPDATE students SET status = ?, updated_at = ? WHERE id = ?";
        jdbcTemplate.update(sql, status, LocalDateTime.now(), studentId);
    }

    public void deleteStudent(Long studentId) {
        String sql = "DELETE FROM students WHERE id = ?";
        jdbcTemplate.update(sql, studentId);
    }

    public List<Student> searchStudents(String searchTerm) {
        String sql = "SELECT * FROM students WHERE (full_name LIKE ? OR student_id LIKE ? OR email LIKE ?) " +
                    "AND status = 'ACTIVE' ORDER BY full_name";
        String searchPattern = "%" + searchTerm + "%";
        return jdbcTemplate.query(sql, new StudentRowMapper(), searchPattern, searchPattern, searchPattern);
    }

    public boolean isStudentIdExists(String studentId) {
        String sql = "SELECT COUNT(*) FROM students WHERE student_id = ?";
        int count = jdbcTemplate.queryForObject(sql, Integer.class, studentId);
        return count > 0;
    }

    public boolean isEmailExists(String email) {
        String sql = "SELECT COUNT(*) FROM students WHERE email = ?";
        int count = jdbcTemplate.queryForObject(sql, Integer.class, email);
        return count > 0;
    }


}