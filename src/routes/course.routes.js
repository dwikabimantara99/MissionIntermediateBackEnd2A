import { Router } from 'express';
import {
  createCourse,
  deleteCourse,
  getAllCourses,
  getCourseById,
  updateCourse
} from '../services/course.service.js';

const router = Router();

function asyncHandler(handler) {
  return (req, res, next) => {
    Promise.resolve(handler(req, res, next)).catch(next);
  };
}

router.get(
  '/',
  asyncHandler(async (req, res) => {
    const courses = await getAllCourses(req.query);

    res.status(200).json({
      success: true,
      message: 'Courses retrieved successfully',
      data: courses
    });
  })
);

router.get(
  '/:id',
  asyncHandler(async (req, res) => {
    const course = await getCourseById(req.params.id);

    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Course retrieved successfully',
      data: course
    });
  })
);

router.post(
  '/',
  asyncHandler(async (req, res) => {
    const course = await createCourse(req.body);

    res.status(201).json({
      success: true,
      message: 'Course created successfully',
      data: course
    });
  })
);

router.patch(
  '/:id',
  asyncHandler(async (req, res) => {
    const course = await updateCourse(req.params.id, req.body);

    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Course updated successfully',
      data: course
    });
  })
);

router.delete(
  '/:id',
  asyncHandler(async (req, res) => {
    const isDeleted = await deleteCourse(req.params.id);

    if (!isDeleted) {
      return res.status(404).json({
        success: false,
        message: 'Course not found'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Course deleted successfully'
    });
  })
);

export default router;
