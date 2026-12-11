/* Seed data for the static web app. Kept in sync with lib/data/app_data.dart */
window.OWNER_WHATSAPP = '628313755507';

window.USERS = [
  { username: 'admin', password: 'admin123', role: 'admin', displayName: 'Administrator' },
  { username: 'owner1', password: 'owner123', role: 'owner', displayName: 'Pak Budi' },
  { username: 'owner2', password: 'owner123', role: 'owner', displayName: 'Bu Sari' },
];

window.SEED_KOSTS = [
  {
    id: 'k1',
    name: 'Kost Melati Nyaman',
    city: 'Jakarta',
    area: 'Kebayoran Baru',
    price: 1500000,
    type: 'Putri',
    description:
      'Kost bersih dan aman, dekat halte TransJakarta dan minimarket. Lingkungan tenang cocok untuk mahasiswi dan karyawan.',
    facilities: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Dapur Bersama', 'Parkir Motor'],
    imageUrl: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1200&q=80&auto=format&fit=crop',
    ownerUsername: 'owner1',
    isAvailable: true,
  },
  {
    id: 'k2',
    name: 'Kost Mawar Residence',
    city: 'Bandung',
    area: 'Dago',
    price: 1800000,
    type: 'Campur',
    description:
      'Dekat kampus ITB dan UNPAD. Akses mudah ke cafe dan pusat kota. Fasilitas lengkap dan modern.',
    facilities: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Laundry', 'Parkir Mobil'],
    imageUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=1200&q=80&auto=format&fit=crop',
    ownerUsername: 'owner1',
    isAvailable: true,
  },
  {
    id: 'k3',
    name: 'Kost Anggrek Putra',
    city: 'Yogyakarta',
    area: 'Sleman',
    price: 900000,
    type: 'Putra',
    description:
      'Harga terjangkau untuk mahasiswa. Suasana asri, 10 menit ke UGM. Termasuk listrik.',
    facilities: ['WiFi', 'Kamar Mandi Luar', 'Dapur Bersama', 'Parkir Motor'],
    imageUrl: 'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?w=1200&q=80&auto=format&fit=crop',
    ownerUsername: 'owner2',
    isAvailable: true,
  },
  {
    id: 'k4',
    name: 'Kost Cendana Exclusive',
    city: 'Surabaya',
    area: 'Sukolilo',
    price: 2200000,
    type: 'Putri',
    description:
      'Kost eksklusif dekat ITS. Keamanan 24 jam, kamar luas dengan balkon. Cocok untuk profesional muda.',
    facilities: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'TV', 'Security 24 Jam', 'Parkir Mobil'],
    imageUrl: 'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=1200&q=80&auto=format&fit=crop',
    ownerUsername: 'owner2',
    isAvailable: true,
  },
  {
    id: 'k5',
    name: 'Kost Flamboyan',
    city: 'Malang',
    area: 'Lowokwaru',
    price: 1200000,
    type: 'Campur',
    description:
      'Lokasi strategis dekat UB dan Polinema. Lingkungan ramah dan nyaman untuk belajar.',
    facilities: ['WiFi', 'Kipas Angin', 'Kamar Mandi Dalam', 'Dapur Bersama', 'Parkir Motor'],
    imageUrl: 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=1200&q=80&auto=format&fit=crop',
    ownerUsername: 'owner1',
    isAvailable: true,
  },
  {
    id: 'k6',
    name: 'Kost Permata Hijau',
    city: 'Semarang',
    area: 'Tembalang',
    price: 1100000,
    type: 'Putra',
    description:
      'Dekat UNDIP, lingkungan sejuk. Kamar bersih dengan meja belajar dan lemari.',
    facilities: ['WiFi', 'Kamar Mandi Dalam', 'Meja Belajar', 'Parkir Motor'],
    imageUrl: 'https://images.unsplash.com/photo-1536376072261-38c75010e6c9?w=1200&q=80&auto=format&fit=crop',
    ownerUsername: 'owner2',
    isAvailable: true,
  },
];
