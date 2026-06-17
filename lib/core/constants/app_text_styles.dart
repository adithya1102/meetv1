import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle display = GoogleFonts.plusJakartaSans(
    fontSize: 28, fontWeight: FontWeight.bold, color: kTextPrimary,
  );
  static TextStyle headline = GoogleFonts.plusJakartaSans(
    fontSize: 22, fontWeight: FontWeight.w600, color: kTextPrimary,
  );
  static TextStyle title = GoogleFonts.plusJakartaSans(
    fontSize: 18, fontWeight: FontWeight.w600, color: kTextPrimary,
  );
  static TextStyle body = GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w400, color: kTextSecondary,
  );
  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w400, color: kTextSecondary,
  );
  static TextStyle bodyPrimary = GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w400, color: kTextPrimary,
  );
  static TextStyle labelMedium = GoogleFonts.inter(
    fontSize: 13, fontWeight: FontWeight.w500, color: kTextPrimary,
  );
  static TextStyle buttonText = GoogleFonts.inter(
    fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white,
  );
}
