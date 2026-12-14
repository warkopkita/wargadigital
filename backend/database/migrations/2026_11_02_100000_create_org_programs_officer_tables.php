<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // 1. Struktur Organisasi RT 007 (dipakai /api/organization-structure)
        if (!Schema::hasTable('organization_structures')) {
            Schema::create('organization_structures', function (Blueprint $table) {
                $table->id();
                $table->string('section_group')->index();
                $table->string('position_title');
                $table->string('names');
                $table->string('phone')->nullable();
                $table->text('description')->nullable();
                $table->string('color', 30)->nullable();
                $table->integer('order_num')->default(0);
                $table->timestamps();
            });
        }

        // 2. Program Kerja RT 007 (dipakai /api/work-programs)
        if (!Schema::hasTable('work_programs')) {
            Schema::create('work_programs', function (Blueprint $table) {
                $table->id();
                $table->integer('program_number')->nullable();
                $table->string('title');
                $table->string('category')->nullable();
                $table->text('description')->nullable();
                $table->string('target_period')->nullable();
                $table->string('pic_name')->nullable();
                $table->string('status')->default('terencana');
                $table->integer('progress')->default(0);
                $table->decimal('budget_estimate', 15, 2)->nullable();
                $table->string('source_fund')->nullable();
                $table->timestamps();
            });
        }

        // 3. Penugasan Tugas Pengurus (dipakai /api/officer-tasks)
        if (!Schema::hasTable('officer_tasks')) {
            Schema::create('officer_tasks', function (Blueprint $table) {
                $table->id();
                $table->string('task_code')->nullable();
                $table->string('title');
                $table->text('description')->nullable();
                $table->string('assigned_to_role');
                $table->string('assigned_to_name')->nullable();
                $table->string('assigned_by')->nullable();
                $table->string('priority')->default('sedang');
                $table->date('deadline')->nullable();
                $table->decimal('budget_allocated', 15, 2)->nullable();
                $table->string('status')->default('pending');
                $table->text('progress_notes')->nullable();
                $table->timestamp('completed_at')->nullable();
                $table->timestamps();
            });
        }

        // 4. Laporan Pengurus Struktural (dipakai /api/officer-reports)
        if (!Schema::hasTable('officer_reports')) {
            Schema::create('officer_reports', function (Blueprint $table) {
                $table->id();
                $table->string('report_code')->nullable();
                $table->string('role');
                $table->string('reporter_name');
                $table->string('reporter_phone')->nullable();
                $table->unsignedBigInteger('task_id')->nullable();
                $table->string('title');
                $table->string('category')->nullable();
                $table->text('description')->nullable();
                $table->string('location')->nullable();
                $table->string('photo_url')->nullable();
                $table->string('status')->default('menunggu_verifikasi');
                $table->text('admin_notes')->nullable();
                $table->string('verified_by')->nullable();
                $table->timestamp('verified_at')->nullable();
                $table->timestamps();
            });
        }

        if (DB::table('organization_structures')->count() === 0) {
            DB::table('organization_structures')->insert([
                ['section_group' => 'pembina_penasihat', 'position_title' => 'Penasihat/Pembina', 'names' => 'Agus Salim', 'phone' => '081299887711', 'description' => 'Penasihat RT 007', 'color' => '#64748b', 'order_num' => 1, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'inti_pengurus', 'position_title' => 'Ketua Pelaksana', 'names' => 'Abi Bardah (Bapak Ondi)', 'phone' => '081234567890', 'description' => 'Ketua Pelaksana Pengurus RT 007', 'color' => '#0f2b5c', 'order_num' => 2, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'inti_pengurus', 'position_title' => 'Wakil Ketua', 'names' => 'Alfansyah A', 'phone' => '081322334455', 'description' => 'Wakil Ketua Pelaksana RT 007', 'color' => '#2563eb', 'order_num' => 3, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'inti_pengurus', 'position_title' => 'Sekretaris', 'names' => 'Aditya .A', 'phone' => '081433445566', 'description' => 'Sekretaris RT 007', 'color' => '#0284c7', 'order_num' => 4, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'inti_pengurus', 'position_title' => 'Bendahara', 'names' => 'M. Chandra. P', 'phone' => '081234567894', 'description' => 'Bendahara RT 007', 'color' => '#059669', 'order_num' => 5, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'divisi_operasional', 'position_title' => 'Keamanan (Linmas)', 'names' => 'Akbar M', 'phone' => '081277665544', 'description' => 'Seksi Keamanan & Linmas', 'color' => '#dc2626', 'order_num' => 6, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'divisi_operasional', 'position_title' => 'Kebersihan & Lingkungan', 'names' => 'Krisna', 'phone' => '081766778899', 'description' => 'Seksi Kebersihan Lingkungan', 'color' => '#16a34a', 'order_num' => 7, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'divisi_operasional', 'position_title' => 'Keagamaan', 'names' => 'M. Hisam', 'phone' => '081655667788', 'description' => 'Seksi Keagamaan', 'color' => '#7c3aed', 'order_num' => 8, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'divisi_operasional', 'position_title' => 'Kegiatan', 'names' => 'Fitriyandi Andot', 'phone' => '081988990011', 'description' => 'Seksi Kegiatan & Olahraga', 'color' => '#ea580c', 'order_num' => 9, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'divisi_operasional', 'position_title' => 'Dokumentasi & IT', 'names' => 'Fahri', 'phone' => '082199001122', 'description' => 'Seksi Dokumentasi & IT', 'color' => '#0891b2', 'order_num' => 10, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'team_pelaksana', 'position_title' => 'Posyandu (Kader)', 'names' => 'Bu Mimin (Ketua PIC Posyandu)', 'phone' => '081234567896', 'description' => 'PIC Posyandu Melati', 'color' => '#db2777', 'order_num' => 11, 'created_at' => now(), 'updated_at' => now()],
                ['section_group' => 'team_pelaksana', 'position_title' => 'Pemuda Karang Taruna', 'names' => 'Pemuda Tegal Gede', 'phone' => '082200112233', 'description' => 'Tim Pemuda Tegal Gede', 'color' => '#ca8a04', 'order_num' => 12, 'created_at' => now(), 'updated_at' => now()],
            ]);
        }

        if (DB::table('work_programs')->count() === 0) {
            DB::table('work_programs')->insert([
                ['program_number' => 1, 'title' => 'Perbaikan Jalan & Pengaspalan Gang', 'category' => 'Infrastruktur', 'description' => 'Perbaikan jalan lingkungan dan pengaspalan gang-gang utama RT 007.', 'target_period' => '2026', 'pic_name' => 'Abi Bardah', 'status' => 'berjalan', 'progress' => 40, 'budget_estimate' => 15000000, 'source_fund' => 'Kas RT & swadaya', 'created_at' => now(), 'updated_at' => now()],
                ['program_number' => 2, 'title' => 'Kerja Bakti Rutin & Kebersihan Lingkungan', 'category' => 'Kebersihan', 'description' => 'Kerja bakti mingguan membersihkan saluran air dan lingkungan.', 'target_period' => 'Rutin mingguan', 'pic_name' => 'Krisna', 'status' => 'berjalan', 'progress' => 75, 'budget_estimate' => 2500000, 'source_fund' => 'Kas RT', 'created_at' => now(), 'updated_at' => now()],
                ['program_number' => 3, 'title' => 'Pengadaan Penerangan Jalan (PJU)', 'category' => 'Keamanan', 'description' => 'Penggantian dan penambahan lampu jalan di titik gelap.', 'target_period' => '2026', 'pic_name' => 'Akbar M', 'status' => 'terencana', 'progress' => 10, 'budget_estimate' => 8000000, 'source_fund' => 'Kas RT & donasi', 'created_at' => now(), 'updated_at' => now()],
                ['program_number' => 4, 'title' => 'Posyandu Balita & Lansia Bulanan', 'category' => 'Kesehatan', 'description' => 'Penimbangan balita, imunisasi, dan pemeriksaan lansia setiap bulan.', 'target_period' => 'Bulanan', 'pic_name' => 'Bu Mimin', 'status' => 'berjalan', 'progress' => 60, 'budget_estimate' => 1200000, 'source_fund' => 'Kas RT', 'created_at' => now(), 'updated_at' => now()],
                ['program_number' => 5, 'title' => 'Keamanan Lingkungan & Siskamling', 'category' => 'Keamanan', 'description' => 'Jadwal ronda malam regu bergilir dan patroli checkpoint QR.', 'target_period' => 'Rutin', 'pic_name' => 'Akbar M', 'status' => 'terealisasi', 'progress' => 100, 'budget_estimate' => 3000000, 'source_fund' => 'Iuran keamanan', 'created_at' => now(), 'updated_at' => now()],
            ]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('officer_reports');
        Schema::dropIfExists('officer_tasks');
        Schema::dropIfExists('work_programs');
        Schema::dropIfExists('organization_structures');
    }
};
