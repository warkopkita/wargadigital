<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // 1. Tabel Polling & Rembug Warga Online
        if (!Schema::hasTable('polls')) {
            Schema::create('polls', function (Blueprint $table) {
                $table->id();
                $table->string('title');
                $table->text('description')->nullable();
                $table->string('category', 50)->default('Musyawarah'); // Musyawarah, Kegiatan, Fasilitas, Pemilihan
                $table->date('start_date');
                $table->date('end_date');
                $table->enum('status', ['aktif', 'selesai'])->default('aktif');
                $table->string('target_audience', 50)->default('Semua Warga');
                $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
                $table->timestamps();
            });
        }

        // 2. Opsi Pilihan Polling
        if (!Schema::hasTable('poll_options')) {
            Schema::create('poll_options', function (Blueprint $table) {
                $table->id();
                $table->foreignId('poll_id')->constrained('polls')->cascadeOnDelete();
                $table->string('option_text');
                $table->integer('votes_count')->default(0);
                $table->timestamps();
            });
        }

        // 3. Suara Masuk (1 Warga = 1 Suara)
        if (!Schema::hasTable('poll_votes')) {
            Schema::create('poll_votes', function (Blueprint $table) {
                $table->id();
                $table->foreignId('poll_id')->constrained('polls')->cascadeOnDelete();
                $table->foreignId('poll_option_id')->constrained('poll_options')->cascadeOnDelete();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->timestamps();

                $table->unique(['poll_id', 'user_id']);
            });
        }

        // 4. Manajemen Kartu Keluarga & Anggota Keluarga Digital
        if (!Schema::hasTable('family_members')) {
            Schema::create('family_members', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete(); // Akun Kepala Keluarga / Warga
                $table->string('family_card_number', 30)->nullable(); // No. KK
                $table->string('nik', 30);
                $table->string('full_name', 150);
                $table->string('relationship', 50)->default('Anak'); // Kepala Keluarga, Istri, Anak, Orang Tua, Famili Lain
                $table->enum('gender', ['L', 'P'])->default('L');
                $table->string('birth_place', 100)->nullable();
                $table->date('birth_date');
                $table->string('religion', 30)->default('Islam');
                $table->string('education', 50)->nullable(); // SD, SMP, SMA/SMK, D3, S1, S2, Belum Sekolah
                $table->string('occupation', 100)->nullable();
                $table->string('blood_type', 10)->default('-');
                $table->string('phone', 30)->nullable();
                $table->string('bpjs_number', 40)->nullable();
                $table->boolean('is_head')->default(false);
                $table->text('notes')->nullable();
                $table->timestamps();
            });
        }

        // 5. Tambah kolom user_id di inventory_loans jika belum ada
        if (Schema::hasTable('inventory_loans')) {
            if (!Schema::hasColumn('inventory_loans', 'user_id')) {
                Schema::table('inventory_loans', function (Blueprint $table) {
                    $table->foreignId('user_id')->nullable()->after('inventory_id')->constrained('users')->nullOnDelete();
                });
            }
        }

        // Seeding Data Awal Polling Rembug Warga
        $adminUser = DB::table('users')->where('role', 'rt')->orWhere('role', 'admin')->first();
        // created_by nullable: null bila belum ada user (hindari pelanggaran FK saat migrate awal)
        $adminId = $adminUser ? $adminUser->id : null;

        $poll1Id = DB::table('polls')->insertGetId([
            'title' => 'Rembug Jadwal Kerja Bakti & Pengaspalan Gang Dahlia',
            'description' => 'Musyawarah penentuan waktu pelaksanaan kerja bakti serentak pembersihan saluran air dan perbaikan jalan paving blok RT 007.',
            'category' => 'Kegiatan Lingkungan',
            'start_date' => date('Y-m-d', strtotime('-2 days')),
            'end_date' => date('Y-m-d', strtotime('+5 days')),
            'status' => 'aktif',
            'target_audience' => 'Semua Warga',
            'created_by' => $adminId,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $opt1 = DB::table('poll_options')->insertGetId([
            'poll_id' => $poll1Id,
            'option_text' => 'Minggu Pagi (Pukul 06:30 - 10:00 WIB)',
            'votes_count' => 14,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $opt2 = DB::table('poll_options')->insertGetId([
            'poll_id' => $poll1Id,
            'option_text' => 'Sabtu Sore (Pukul 15:30 - 18:00 WIB)',
            'votes_count' => 5,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $opt3 = DB::table('poll_options')->insertGetId([
            'poll_id' => $poll1Id,
            'option_text' => 'Minggu Sore Setelah Ashar (Pukul 15:45 - 18:00 WIB)',
            'votes_count' => 2,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $poll2Id = DB::table('polls')->insertGetId([
            'title' => 'Usulan Pengadaan Penerangan Lampu Solar Cell di Ujung Gang 4',
            'description' => 'Apakah warga setuju alokasi sebagian kas lingkungan bulan depan dialokasikan untuk 2 unit lampu jalan bertenaga surya di titik gelap pos ronda?',
            'category' => 'Fasilitas & Keamanan',
            'start_date' => date('Y-m-d', strtotime('-1 days')),
            'end_date' => date('Y-m-d', strtotime('+7 days')),
            'status' => 'aktif',
            'target_audience' => 'Semua Warga',
            'created_by' => $adminId,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::table('poll_options')->insert([
            ['poll_id' => $poll2Id, 'option_text' => 'Sangat Setuju (Segera direalisasikan)', 'votes_count' => 22, 'created_at' => now(), 'updated_at' => now()],
            ['poll_id' => $poll2Id, 'option_text' => 'Setuju, asalkan spesifikasi awet & garansi', 'votes_count' => 8, 'created_at' => now(), 'updated_at' => now()],
            ['poll_id' => $poll2Id, 'option_text' => 'Tunda dulu (Prioritaskan perbaikan saluran)', 'votes_count' => 3, 'created_at' => now(), 'updated_at' => now()],
        ]);

        // Seeding Data Keluarga Warga
        $wargaUsers = DB::table('users')->where('role', 'warga')->get();
        if ($wargaUsers->count() > 0) {
            foreach ($wargaUsers as $user) {
                // Kepala Keluarga
                DB::table('family_members')->insert([
                    'user_id' => $user->id,
                    'family_card_number' => '3201072304900007',
                    'nik' => $user->nik ?? '3201071205850001',
                    'full_name' => $user->name,
                    'relationship' => 'Kepala Keluarga',
                    'gender' => 'L',
                    'birth_place' => 'Bogor',
                    'birth_date' => '1985-05-12',
                    'religion' => 'Islam',
                    'education' => 'S1 Teknik',
                    'occupation' => 'Karyawan Swasta',
                    'blood_type' => 'O',
                    'phone' => $user->phone ?? '081298765432',
                    'bpjs_number' => '000129384756',
                    'is_head' => true,
                    'notes' => 'Kepala Rumah Tangga aktif di RT 007',
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                // Istri
                DB::table('family_members')->insert([
                    'user_id' => $user->id,
                    'family_card_number' => '3201072304900007',
                    'nik' => '3201075508880003',
                    'full_name' => 'Siti Nurhaliza',
                    'relationship' => 'Istri',
                    'gender' => 'P',
                    'birth_place' => 'Bandung',
                    'birth_date' => '1988-08-15',
                    'religion' => 'Islam',
                    'education' => 'D3 Akuntansi',
                    'occupation' => 'Wirausaha / Ibu Rumah Tangga',
                    'blood_type' => 'A',
                    'phone' => '081387654321',
                    'bpjs_number' => '000129384757',
                    'is_head' => false,
                    'notes' => 'Kader aktif Posyandu Melati',
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                // Anak Pertama
                DB::table('family_members')->insert([
                    'user_id' => $user->id,
                    'family_card_number' => '3201072304900007',
                    'nik' => '3201071004140002',
                    'full_name' => 'Ahmad Raihan Pratama',
                    'relationship' => 'Anak',
                    'gender' => 'L',
                    'birth_place' => 'Bogor',
                    'birth_date' => '2014-04-10',
                    'religion' => 'Islam',
                    'education' => 'SMP Kelas 1',
                    'occupation' => 'Pelajar',
                    'blood_type' => 'O',
                    'phone' => null,
                    'bpjs_number' => '000129384758',
                    'is_head' => false,
                    'notes' => null,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                // Anak Kedua
                DB::table('family_members')->insert([
                    'user_id' => $user->id,
                    'family_card_number' => '3201072304900007',
                    'nik' => '3201076211200001',
                    'full_name' => 'Zahra Aulia Putri',
                    'relationship' => 'Anak',
                    'gender' => 'P',
                    'birth_place' => 'Bogor',
                    'birth_date' => '2020-11-22',
                    'religion' => 'Islam',
                    'education' => 'TK / PAUD',
                    'occupation' => 'Belum Bekerja',
                    'blood_type' => 'A',
                    'phone' => null,
                    'bpjs_number' => '000129384759',
                    'is_head' => false,
                    'notes' => 'Rutin imunisasi di Posyandu RT 007',
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
                break; // cukup 1 keluarga awal untuk contoh
            }
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('family_members');
        Schema::dropIfExists('poll_votes');
        Schema::dropIfExists('poll_options');
        Schema::dropIfExists('polls');
    }
};
