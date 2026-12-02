#!/usr/bin/env bash
# Run from the ROOT of your Laravel project (after .env is configured).
set -e

php artisan make:model Student -m
php artisan make:model Course -m
mkdir -p resources/views/student resources/views/course

f=$(ls database/migrations/*create_students_table.php)
cat > "$f" <<'EOF_1'
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
public function up(): void
{
    Schema::create('students', function (Blueprint $table) {
        $table->id();
        $table->string('name');
        $table->string('email')->unique();
        $table->string('phone');
        $table->text('address')->nullable();
        $table->date('date_of_birth')->nullable();
        $table->timestamps();
    });
}

    public function down(): void
    {
        Schema::dropIfExists('students');
    }
};
EOF_1

f=$(ls database/migrations/*create_courses_table.php)
cat > "$f" <<'EOF_2'
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
public function up(): void
{
    Schema::create('courses', function (Blueprint $table) {
        $table->id();
        $table->string('name');
        $table->text('description')->nullable();
        $table->unsignedInteger('duration');            // weeks
        $table->decimal('fee', 10, 2);
        $table->enum('difficulty', ['Easy', 'Medium', 'Hard']);
        $table->boolean('is_active')->default(true);
        $table->timestamps();
    });
}

    public function down(): void
    {
        Schema::dropIfExists('courses');
    }
};
EOF_2

cat > app/Models/Student.php <<'EOF_3'
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Student extends Model
{
    protected $fillable = ['name', 'email', 'phone', 'address', 'date_of_birth'];
}
EOF_3

cat > app/Models/Course.php <<'EOF_4'
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Course extends Model
{
    protected $fillable = [
        'name', 'description', 'duration', 'fee', 'difficulty', 'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'fee'       => 'decimal:2',
    ];
}
EOF_4

cat > resources/views/student/list.blade.php <<'EOF_5'
<!DOCTYPE html>
<html>
<head><title>Students</title></head>
<body>
<h1>Students</h1>

@if(session('success'))
    <p style="color:green">{{ session('success') }}</p>
@endif

<a href="/students/create">Create Student</a> |
<a href="/courses">Courses</a>
<br><br>

<table border="1" cellpadding="10">
    <thead>
        <tr><th>ID</th><th>Name</th><th>Email</th><th>Phone</th><th>Actions</th></tr>
    </thead>
    <tbody>
    @forelse($students as $student)
        <tr>
            <td>{{ $student->id }}</td>
            <td>{{ $student->name }}</td>
            <td>{{ $student->email }}</td>
            <td>{{ $student->phone }}</td>
            <td>
                <a href="/students/{{ $student->id }}">View</a>
                <a href="/students/{{ $student->id }}/edit">Edit</a>
                <form action="/students/{{ $student->id }}" method="POST" style="display:inline"
                      onsubmit="return confirm('Delete this student?')">
                    @csrf
                    @method('DELETE')
                    <button type="submit">Delete</button>
                </form>
            </td>
        </tr>
    @empty
        <tr><td colspan="5">No students found.</td></tr>
    @endforelse
    </tbody>
</table>
</body>
</html>
EOF_5

cat > resources/views/student/create.blade.php <<'EOF_6'
<!DOCTYPE html>
<html>
<head><title>Create Student</title></head>
<body>
<h1>Create Student</h1>

@if($errors->any())
    <div style="color:red">
        <h3>Please fix the following errors:</h3>
        <ul>
            @foreach($errors->all() as $error)
                <li>{{ $error }}</li>
            @endforeach
        </ul>
    </div>
@endif

<form action="/students" method="POST">
    @csrf

    <div>
        <label for="name">Name</label>
        <input type="text" id="name" name="name" value="{{ old('name') }}">
    </div><br>

    <div>
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="{{ old('email') }}">
    </div><br>

    <div>
        <label for="phone">Phone</label>
        <input type="text" id="phone" name="phone" value="{{ old('phone') }}">
    </div><br>

    <div>
        <label for="address">Address</label>
        <textarea id="address" name="address">{{ old('address') }}</textarea>
    </div><br>

    <div>
        <label for="date_of_birth">Date of Birth</label>
        <input type="date" id="date_of_birth" name="date_of_birth" value="{{ old('date_of_birth') }}">
    </div><br>

    <button type="submit">Create Student</button>
</form>
<br>
<a href="/students">Back to Students</a>
</body>
</html>
EOF_6

cat > resources/views/student/edit.blade.php <<'EOF_7'
<!DOCTYPE html>
<html>
<head><title>Edit Student</title></head>
<body>
<h1>Edit Student</h1>

@if($errors->any())
    <div style="color:red">
        <h3>Please fix the following errors:</h3>
        <ul>
            @foreach($errors->all() as $error)
                <li>{{ $error }}</li>
            @endforeach
        </ul>
    </div>
@endif

<form action="/students/{{ $student->id }}" method="POST">
    @csrf
    @method('PUT')

    <div>
        <label for="name">Name</label>
        <input type="text" id="name" name="name" value="{{ old('name', $student->name) }}">
    </div><br>

    <div>
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="{{ old('email', $student->email) }}">
    </div><br>

    <div>
        <label for="phone">Phone</label>
        <input type="text" id="phone" name="phone" value="{{ old('phone', $student->phone) }}">
    </div><br>

    <div>
        <label for="address">Address</label>
        <textarea id="address" name="address">{{ old('address', $student->address) }}</textarea>
    </div><br>

    <div>
        <label for="date_of_birth">Date of Birth</label>
        <input type="date" id="date_of_birth" name="date_of_birth"
               value="{{ old('date_of_birth', $student->date_of_birth) }}">
    </div><br>

    <button type="submit">Update Student</button>
</form>
<br>
<a href="/students">Back to Students</a>
</body>
</html>
EOF_7

cat > resources/views/student/detail.blade.php <<'EOF_8'
<!DOCTYPE html>
<html>
<head><title>Student Details</title></head>
<body>
<h1>Student Details</h1>

@if(session('success'))
    <p style="color:green">{{ session('success') }}</p>
@endif

<p><strong>ID:</strong> {{ $student->id }}</p>
<p><strong>Name:</strong> {{ $student->name }}</p>
<p><strong>Email:</strong> {{ $student->email }}</p>
<p><strong>Phone:</strong> {{ $student->phone }}</p>
<p><strong>Address:</strong> {{ $student->address }}</p>
<p><strong>Date of Birth:</strong> {{ $student->date_of_birth }}</p>
<p><strong>Created:</strong> {{ $student->created_at }}</p>
<p><strong>Updated:</strong> {{ $student->updated_at }}</p>

<a href="/students/{{ $student->id }}/edit">Edit Student</a><br>
<a href="/students">Back to Students</a>
</body>
</html>
EOF_8

cat > resources/views/course/list.blade.php <<'EOF_9'
<!DOCTYPE html>
<html>
<head><title>Courses</title></head>
<body>
<h1>Courses</h1>

@if(session('success'))
    <p style="color:green">{{ session('success') }}</p>
@endif

<a href="/courses/create">Create Course</a> |
<a href="/students">Students</a>
<br><br>

<table border="1" cellpadding="10">
    <thead>
        <tr>
            <th>ID</th><th>Name</th><th>Duration (weeks)</th><th>Fee</th>
            <th>Difficulty</th><th>Active</th><th>Actions</th>
        </tr>
    </thead>
    <tbody>
    @forelse($courses as $course)
        <tr>
            <td>{{ $course->id }}</td>
            <td>{{ $course->name }}</td>
            <td>{{ $course->duration }}</td>
            <td>{{ number_format($course->fee, 2) }}</td>
            <td>{{ $course->difficulty }}</td>
            <td>{{ $course->is_active ? 'Yes' : 'No' }}</td>
            <td>
                <a href="/courses/{{ $course->id }}">View</a>
                <a href="/courses/{{ $course->id }}/edit">Edit</a>
                <form action="/courses/{{ $course->id }}" method="POST" style="display:inline"
                      onsubmit="return confirm('Delete this course?')">
                    @csrf
                    @method('DELETE')
                    <button type="submit">Delete</button>
                </form>
            </td>
        </tr>
    @empty
        <tr><td colspan="7">No courses found.</td></tr>
    @endforelse
    </tbody>
</table>
</body>
</html>
EOF_9

cat > resources/views/course/create.blade.php <<'EOF_10'
<!DOCTYPE html>
<html>
<head><title>Create Course</title></head>
<body>
<h1>Create Course</h1>

@if($errors->any())
    <div style="color:red">
        <h3>Please fix the following errors:</h3>
        <ul>
            @foreach($errors->all() as $error)
                <li>{{ $error }}</li>
            @endforeach
        </ul>
    </div>
@endif

<form action="/courses" method="POST">
    @csrf

    <div>
        <label for="name">Name</label>
        <input type="text" id="name" name="name" value="{{ old('name') }}">
    </div><br>

    <div>
        <label for="description">Description</label>
        <textarea id="description" name="description">{{ old('description') }}</textarea>
    </div><br>

    <div>
        <label for="duration">Duration (weeks)</label>
        <input type="number" id="duration" name="duration" min="1" value="{{ old('duration') }}">
    </div><br>

    <div>
        <label for="fee">Fee</label>
        <input type="number" id="fee" name="fee" step="0.01" min="0" value="{{ old('fee') }}">
    </div><br>

    <div>
        <label for="difficulty">Difficulty</label>
        <select id="difficulty" name="difficulty">
            <option value="">-- Select --</option>
            @foreach(['Easy', 'Medium', 'Hard'] as $level)
                <option value="{{ $level }}" @selected(old('difficulty') === $level)>{{ $level }}</option>
            @endforeach
        </select>
    </div><br>

    <div>
        <input type="hidden" name="is_active" value="0">
        <input type="checkbox" id="is_active" name="is_active" value="1"
               @checked(old('is_active', '1') == '1')>
        <label for="is_active">Currently provided (active)</label>
    </div><br>

    <button type="submit">Create Course</button>
</form>
<br>
<a href="/courses">Back to Courses</a>
</body>
</html>
EOF_10

cat > resources/views/course/edit.blade.php <<'EOF_11'
<!DOCTYPE html>
<html>
<head><title>Edit Course</title></head>
<body>
<h1>Edit Course</h1>

@if($errors->any())
    <div style="color:red">
        <h3>Please fix the following errors:</h3>
        <ul>
            @foreach($errors->all() as $error)
                <li>{{ $error }}</li>
            @endforeach
        </ul>
    </div>
@endif

<form action="/courses/{{ $course->id }}" method="POST">
    @csrf
    @method('PUT')

    <div>
        <label for="name">Name</label>
        <input type="text" id="name" name="name" value="{{ old('name', $course->name) }}">
    </div><br>

    <div>
        <label for="description">Description</label>
        <textarea id="description" name="description">{{ old('description', $course->description) }}</textarea>
    </div><br>

    <div>
        <label for="duration">Duration (weeks)</label>
        <input type="number" id="duration" name="duration" min="1"
               value="{{ old('duration', $course->duration) }}">
    </div><br>

    <div>
        <label for="fee">Fee</label>
        <input type="number" id="fee" name="fee" step="0.01" min="0"
               value="{{ old('fee', $course->fee) }}">
    </div><br>

    <div>
        <label for="difficulty">Difficulty</label>
        <select id="difficulty" name="difficulty">
            @foreach(['Easy', 'Medium', 'Hard'] as $level)
                <option value="{{ $level }}" @selected(old('difficulty', $course->difficulty) === $level)>{{ $level }}</option>
            @endforeach
        </select>
    </div><br>

    <div>
        <input type="hidden" name="is_active" value="0">
        <input type="checkbox" id="is_active" name="is_active" value="1"
               @checked(old('is_active', $course->is_active ? '1' : '0') == '1')>
        <label for="is_active">Currently provided (active)</label>
    </div><br>

    <button type="submit">Update Course</button>
</form>
<br>
<a href="/courses">Back to Courses</a>
</body>
</html>
EOF_11

cat > resources/views/course/detail.blade.php <<'EOF_12'
<!DOCTYPE html>
<html>
<head><title>Course Details</title></head>
<body>
<h1>Course Details</h1>

@if(session('success'))
    <p style="color:green">{{ session('success') }}</p>
@endif

<p><strong>ID:</strong> {{ $course->id }}</p>
<p><strong>Name:</strong> {{ $course->name }}</p>
<p><strong>Description:</strong> {{ $course->description }}</p>
<p><strong>Duration:</strong> {{ $course->duration }} weeks</p>
<p><strong>Fee:</strong> {{ number_format($course->fee, 2) }}</p>
<p><strong>Difficulty:</strong> {{ $course->difficulty }}</p>
<p><strong>Active:</strong> {{ $course->is_active ? 'Yes' : 'No' }}</p>
<p><strong>Created:</strong> {{ $course->created_at }}</p>
<p><strong>Updated:</strong> {{ $course->updated_at }}</p>

<a href="/courses/{{ $course->id }}/edit">Edit Course</a><br>
<a href="/courses">Back to Courses</a>
</body>
</html>
EOF_12

cat > routes/web.php <<'EOF_13'
<?php

use App\Models\Course;
use App\Models\Student;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Validation\Rule;

Route::get('/', fn () => redirect('/students'));

/* ===================== STUDENTS ===================== */

Route::get('/students', function () {
    return view('student.list', ['students' => Student::all()]);
})->name('students.index');

Route::get('/students/create', function () {
    return view('student.create');
})->name('students.create');

Route::post('/students', function (Request $request) {
    $validated = $request->validate([
        'name'          => 'required|string|max:255',
        'email'         => 'required|email|max:255|unique:students,email',
        'phone'         => 'required|string|max:20',
        'address'       => 'nullable|string|max:500',
        'date_of_birth' => 'nullable|date',
    ]);

    $student = Student::create($validated);

    return redirect()->route('students.index')
        ->with('success', "Student {$student->name} created successfully!");
})->name('students.store');

Route::get('/students/{id}', function ($id) {
    return view('student.detail', ['student' => Student::findOrFail($id)]);
})->name('students.show');

Route::get('/students/{id}/edit', function ($id) {
    return view('student.edit', ['student' => Student::findOrFail($id)]);
})->name('students.edit');

Route::put('/students/{id}', function (Request $request, $id) {
    $student = Student::findOrFail($id);

    $validated = $request->validate([
        'name'          => 'required|string|max:255',
        'email'         => ['required', 'email', 'max:255',
                            Rule::unique('students', 'email')->ignore($student->id)],
        'phone'         => 'required|string|max:20',
        'address'       => 'nullable|string|max:500',
        'date_of_birth' => 'nullable|date',
    ]);

    $student->update($validated);

    return redirect()->route('students.show', $student->id)
        ->with('success', 'Student updated successfully!');
})->name('students.update');

Route::delete('/students/{id}', function ($id) {
    Student::findOrFail($id)->delete();

    return redirect()->route('students.index')
        ->with('success', 'Student deleted successfully!');
})->name('students.destroy');

/* ===================== COURSES ===================== */

Route::get('/courses', function () {
    return view('course.list', ['courses' => Course::all()]);
})->name('courses.index');

Route::get('/courses/create', function () {
    return view('course.create');
})->name('courses.create');

Route::post('/courses', function (Request $request) {
    $validated = $request->validate([
        'name'        => 'required|string|max:255',
        'description' => 'nullable|string|max:1000',
        'duration'    => 'required|integer|min:1|max:520',
        'fee'         => 'required|numeric|min:0|max:99999999.99',
        'difficulty'  => ['required', Rule::in(['Easy', 'Medium', 'Hard'])],
        'is_active'   => 'nullable|boolean',
    ]);
    $validated['is_active'] = $request->boolean('is_active');

    $course = Course::create($validated);

    return redirect()->route('courses.index')
        ->with('success', "Course {$course->name} created successfully!");
})->name('courses.store');

Route::get('/courses/{id}', function ($id) {
    return view('course.detail', ['course' => Course::findOrFail($id)]);
})->name('courses.show');

Route::get('/courses/{id}/edit', function ($id) {
    return view('course.edit', ['course' => Course::findOrFail($id)]);
})->name('courses.edit');

Route::put('/courses/{id}', function (Request $request, $id) {
    $course = Course::findOrFail($id);

    $validated = $request->validate([
        'name'        => 'required|string|max:255',
        'description' => 'nullable|string|max:1000',
        'duration'    => 'required|integer|min:1|max:520',
        'fee'         => 'required|numeric|min:0|max:99999999.99',
        'difficulty'  => ['required', Rule::in(['Easy', 'Medium', 'Hard'])],
        'is_active'   => 'nullable|boolean',
    ]);
    $validated['is_active'] = $request->boolean('is_active');

    $course->update($validated);

    return redirect()->route('courses.show', $course->id)
        ->with('success', 'Course updated successfully!');
})->name('courses.update');

Route::delete('/courses/{id}', function ($id) {
    Course::findOrFail($id)->delete();

    return redirect()->route('courses.index')
        ->with('success', 'Course deleted successfully!');
})->name('courses.destroy');
EOF_13

php artisan migrate
echo "Done. Start the server with: php artisan serve"
