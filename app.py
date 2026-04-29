from flask import Flask, render_template, request, jsonify, redirect, url_for, flash
from supabase import create_client, Client
from dotenv import load_dotenv
import os

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv('FLASK_SECRET_KEY')

SUPABASE_URL = os.getenv('SUPABASE_URL')
SUPABASE_KEY = os.getenv('SUPABASE_KEY')
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)


# ─────────────────────────────────────────────
# HALAMAN UTAMA - Rekomendasi
# ─────────────────────────────────────────────
@app.route('/')
def index():
    bahan_list = supabase.table('bahan').select('*').order('nama').execute()
    return render_template('index.html', bahan_list=bahan_list.data)


@app.route('/rekomendasi', methods=['POST'])
def rekomendasi():
    data = request.get_json()
    bahan_dipilih = data.get('bahan_ids', [])

    if not bahan_dipilih:
        return jsonify({'error': 'Pilih minimal satu bahan'}), 400

    # Ambil semua menu dengan bahan-bahannya
    semua_menu = supabase.table('menu').select(
        '*, menu_bahan(bahan_id, jumlah, keterangan, bahan(id, nama, satuan))'
    ).execute()

    hasil = []
    for menu in semua_menu.data:
        bahan_menu = menu.get('menu_bahan', [])
        total_bahan = len(bahan_menu)
        if total_bahan == 0:
            continue

        bahan_menu_ids = [mb['bahan_id'] for mb in bahan_menu]
        bahan_cocok = [bid for bid in bahan_dipilih if bid in bahan_menu_ids]
        bahan_kurang = [mb for mb in bahan_menu if mb['bahan_id'] not in bahan_dipilih]

        persentase = round((len(bahan_cocok) / total_bahan) * 100)

        if persentase > 0:
            hasil.append({
                'id': menu['id'],
                'nama': menu['nama'],
                'deskripsi': menu['deskripsi'],
                'waktu_masak': menu['waktu_masak'],
                'porsi': menu['porsi'],
                'tingkat_kesulitan': menu['tingkat_kesulitan'],
                'persentase': persentase,
                'total_bahan': total_bahan,
                'bahan_cocok': len(bahan_cocok),
                'bahan_kurang': [
                    {'nama': b['bahan']['nama'], 'jumlah': b['jumlah'], 'satuan': b['bahan']['satuan']}
                    for b in bahan_kurang
                ],
                'bahan_tersedia': [
                    mb['bahan']['nama'] for mb in bahan_menu if mb['bahan_id'] in bahan_dipilih
                ]
            })

    hasil.sort(key=lambda x: x['persentase'], reverse=True)
    return jsonify({'hasil': hasil})


@app.route('/menu/<menu_id>')
def detail_menu(menu_id):
    menu = supabase.table('menu').select(
        '*, menu_bahan(jumlah, keterangan, bahan(nama, satuan)), langkah_memasak(*)'
    ).eq('id', menu_id).single().execute()

    if not menu.data:
        flash('Menu tidak ditemukan', 'error')
        return redirect(url_for('index'))

    menu_data = menu.data
    menu_data['langkah_memasak'] = sorted(
        menu_data.get('langkah_memasak', []), key=lambda x: x['urutan']
    )
    return render_template('detail_menu.html', menu=menu_data)


# ─────────────────────────────────────────────
# CRUD MENU
# ─────────────────────────────────────────────
@app.route('/admin/menu')
def admin_menu():
    menu_list = supabase.table('menu').select('*').order('nama').execute()
    return render_template('admin/menu_list.html', menu_list=menu_list.data)


@app.route('/admin/menu/tambah', methods=['GET', 'POST'])
def tambah_menu():
    if request.method == 'POST':
        data = {
            'nama': request.form['nama'],
            'deskripsi': request.form['deskripsi'],
            'waktu_masak': int(request.form['waktu_masak']),
            'porsi': int(request.form['porsi']),
            'tingkat_kesulitan': request.form['tingkat_kesulitan'],
        }
        result = supabase.table('menu').insert(data).execute()
        menu_id = result.data[0]['id']

        # Simpan bahan-bahan
        bahan_ids = request.form.getlist('bahan_id[]')
        jumlah_list = request.form.getlist('jumlah[]')
        keterangan_list = request.form.getlist('keterangan[]')

        for i, bahan_id in enumerate(bahan_ids):
            if bahan_id:
                supabase.table('menu_bahan').insert({
                    'menu_id': menu_id,
                    'bahan_id': bahan_id,
                    'jumlah': float(jumlah_list[i]) if jumlah_list[i] else 0,
                    'keterangan': keterangan_list[i] if i < len(keterangan_list) else ''
                }).execute()

        # Simpan langkah memasak
        langkah_list = request.form.getlist('langkah[]')
        for idx, langkah in enumerate(langkah_list, 1):
            if langkah.strip():
                supabase.table('langkah_memasak').insert({
                    'menu_id': menu_id,
                    'urutan': idx,
                    'instruksi': langkah
                }).execute()

        flash('Menu berhasil ditambahkan!', 'success')
        return redirect(url_for('admin_menu'))

    bahan_list = supabase.table('bahan').select('*').order('nama').execute()
    return render_template('admin/menu_form.html', menu=None, bahan_list=bahan_list.data)


@app.route('/admin/menu/edit/<menu_id>', methods=['GET', 'POST'])
def edit_menu(menu_id):
    if request.method == 'POST':
        data = {
            'nama': request.form['nama'],
            'deskripsi': request.form['deskripsi'],
            'waktu_masak': int(request.form['waktu_masak']),
            'porsi': int(request.form['porsi']),
            'tingkat_kesulitan': request.form['tingkat_kesulitan'],
        }
        supabase.table('menu').update(data).eq('id', menu_id).execute()

        # Hapus bahan lama & langkah lama
        supabase.table('menu_bahan').delete().eq('menu_id', menu_id).execute()
        supabase.table('langkah_memasak').delete().eq('menu_id', menu_id).execute()

        # Simpan bahan baru
        bahan_ids = request.form.getlist('bahan_id[]')
        jumlah_list = request.form.getlist('jumlah[]')
        keterangan_list = request.form.getlist('keterangan[]')

        for i, bahan_id in enumerate(bahan_ids):
            if bahan_id:
                supabase.table('menu_bahan').insert({
                    'menu_id': menu_id,
                    'bahan_id': bahan_id,
                    'jumlah': float(jumlah_list[i]) if jumlah_list[i] else 0,
                    'keterangan': keterangan_list[i] if i < len(keterangan_list) else ''
                }).execute()

        # Simpan langkah baru
        langkah_list = request.form.getlist('langkah[]')
        for idx, langkah in enumerate(langkah_list, 1):
            if langkah.strip():
                supabase.table('langkah_memasak').insert({
                    'menu_id': menu_id,
                    'urutan': idx,
                    'instruksi': langkah
                }).execute()

        flash('Menu berhasil diperbarui!', 'success')
        return redirect(url_for('admin_menu'))

    menu = supabase.table('menu').select(
        '*, menu_bahan(jumlah, keterangan, bahan(id, nama, satuan)), langkah_memasak(*)'
    ).eq('id', menu_id).single().execute()

    bahan_list = supabase.table('bahan').select('*').order('nama').execute()
    menu_data = menu.data
    menu_data['langkah_memasak'] = sorted(
        menu_data.get('langkah_memasak', []), key=lambda x: x['urutan']
    )
    return render_template('admin/menu_form.html', menu=menu_data, bahan_list=bahan_list.data)


@app.route('/admin/menu/hapus/<menu_id>', methods=['POST'])
def hapus_menu(menu_id):
    supabase.table('menu').delete().eq('id', menu_id).execute()
    flash('Menu berhasil dihapus!', 'success')
    return redirect(url_for('admin_menu'))


# ─────────────────────────────────────────────
# CRUD BAHAN
# ─────────────────────────────────────────────
@app.route('/admin/bahan')
def admin_bahan():
    bahan_list = supabase.table('bahan').select('*').order('nama').execute()
    return render_template('admin/bahan_list.html', bahan_list=bahan_list.data)


@app.route('/admin/bahan/tambah', methods=['POST'])
def tambah_bahan():
    data = {
        'nama': request.form['nama'],
        'satuan': request.form['satuan'],
    }
    try:
        supabase.table('bahan').insert(data).execute()
        flash('Bahan berhasil ditambahkan!', 'success')
    except Exception:
        flash('Bahan sudah ada atau terjadi kesalahan!', 'error')
    return redirect(url_for('admin_bahan'))


@app.route('/admin/bahan/edit/<bahan_id>', methods=['POST'])
def edit_bahan(bahan_id):
    data = {
        'nama': request.form['nama'],
        'satuan': request.form['satuan'],
    }
    supabase.table('bahan').update(data).eq('id', bahan_id).execute()
    flash('Bahan berhasil diperbarui!', 'success')
    return redirect(url_for('admin_bahan'))


@app.route('/admin/bahan/hapus/<bahan_id>', methods=['POST'])
def hapus_bahan(bahan_id):
    supabase.table('bahan').delete().eq('id', bahan_id).execute()
    flash('Bahan berhasil dihapus!', 'success')
    return redirect(url_for('admin_bahan'))


@app.route('/api/bahan')
def api_bahan():
    bahan_list = supabase.table('bahan').select('*').order('nama').execute()
    return jsonify(bahan_list.data)


if __name__ == '__main__':
    app.run(debug=True)
