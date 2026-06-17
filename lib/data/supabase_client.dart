import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://pzqyuegqwpbptiijmbuy.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB6cXl1ZWdxd3BicHRpaWptYnV5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA1NzU3OTcsImV4cCI6MjA5NjE1MTc5N30.qErX22ENtoIhpFf4R8vhRxgMqU7bpY7xIy1m8Bfxf6I';

SupabaseClient get supabase => Supabase.instance.client;
