package com.example.qrcode.service;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.qrcode.dao.StudentDAO;
import com.example.qrcode.model.Student;

@Service
public class StudentService {

    @Autowired
    private StudentDAO studentDAO;

    public Student createStudent(Student student) {
        return studentDAO.createStudent(student);
    }

    public Student getStudentById(Long id) {
        return studentDAO.getStudentById(id);
    }

    public Student getStudentByStudentId(String studentId) {
        return studentDAO.getStudentByStudentId(studentId);
    }

    public Student getStudentByEmail(String email) {
        return studentDAO.getStudentByEmail(email);
    }

    public List<Student> getStudentsByClassName(String className) {
        return studentDAO.getStudentsByClassName(className);
    }

    public List<Student> getStudentsByMajor(String major) {
        return studentDAO.getStudentsByMajor(major);
    }

    public List<Student> getAllActiveStudents() {
        return studentDAO.getAllActiveStudents();
    }

    public void updateStudent(Student student) {
        student.setUpdatedAt(LocalDateTime.now());
        studentDAO.updateStudent(student);
    }

    public void updateStudentStatus(Long studentId, String status) {
        studentDAO.updateStudentStatus(studentId, status);
    }

    public void deleteStudent(Long studentId) {
        studentDAO.deleteStudent(studentId);
    }

    public List<Student> searchStudents(String searchTerm) {
        return studentDAO.searchStudents(searchTerm);
    }

    public boolean isStudentIdExists(String studentId) {
        return studentDAO.isStudentIdExists(studentId);
    }

    public boolean isEmailExists(String email) {
        return studentDAO.isEmailExists(email);
    }

    public boolean isStudentActive(String studentId) {
        Student student = getStudentByStudentId(studentId);
        return student != null && "ACTIVE".equals(student.getStatus());
    }


}