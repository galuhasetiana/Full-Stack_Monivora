@extends('layouts.app')

@section('title', 'Tambah Transaksi')

@push('styles')
<style>
.page-transaksi{
    max-width:1200px;
    margin:0 auto;
    padding:20px;
}

.toggle-wrap{
    display:flex;
    gap:35px;
    margin-bottom:50px;
}

.toggle-btn{
    flex:1;
    height:80px;
    border:none;
    border-radius:35px;
    background:#3E3F47;
    color:#BDBDBD;
    font-size:20px;
    font-weight:500;
    cursor:pointer;
    transition:.3s;
}

.toggle-btn.active{
    background:#B87A3A;
    color:white;
}

.form-layout{
    display:grid;
    grid-template-columns:1fr 420px;
    gap:40px;
    align-items:start;
}

.form-left{
    display:flex;
    flex-direction:column;
    gap:35px;
}

.form-group label{
    display:block;
    color:white;
    font-size:16px;
    font-weight:600;
    margin-bottom:12px;
}

.form-group input{
    width:100%;
    height:78px;
    border:none;
    border-radius:18px;
    background:#1D1E33;
    color:white;
    padding:0 20px;
    font-size:18px;
}

.form-group input:focus{
    outline:none;
    border:1px solid #B87A3A;
}

.ai-card{
    background:#1D1E33;
    border-radius:22px;
    min-height:440px;
    padding:22px;
    position:relative;
}

.ai-title{
    color:white;
    font-size:16px;
    font-weight:600;
}

.ai-content{
    height:320px;
    display:flex;
    flex-direction:column;
    justify-content:center;
    align-items:center;
}

.ai-icon{
    font-size:64px;
    color:#B87A3A;
}

.ai-category{
    color:white;
    font-size:22px;
    margin-top:10px;
}

.ai-footer{
    position:absolute;
    bottom:20px;
    left:20px;
    color:white;
    font-size:15px;
}

.ai-footer a{
    color:white;
    text-decoration:underline;
}

.btn-wrap{
    text-align:center;
    margin-top:50px;
}

.btn-submit{
    width:180px;
    height:58px;
    border:none;
    border-radius:30px;
    background:#B87A3A;
    color:white;
    font-size:18px;
    cursor:pointer;
}

.btn-submit:hover{
    background:#9d672f;
}
</style>
@endpush

@section('content')
<div class="page-transaksi">

    <form method="POST" action="{{ route('transaksi.store') }}">
    @csrf

    <div class="toggle-wrap">
        <button type="button"
            id="btnPengeluaran"
            class="toggle-btn active">
            Pengeluaran
        </button>

        <button type="button"
            id="btnPemasukan"
            class="toggle-btn">
            Pemasukan
        </button>
    </div>

    <input type="hidden"
        name="jenis"
        id="jenisInput"
        value="Pengeluaran">

    <input type="hidden"
        name="kategori"
        id="kategoriInput">

    <div class="form-layout">

        <div class="form-left">

            <div class="form-group">
                <label>Tanggal</label>
                <input
                    type="date"
                    name="tanggal"
                    value="{{ date('Y-m-d') }}">
            </div>

            <div class="form-group">
                <label>Keterangan</label>
                <input
                    type="text"
                    id="keterangan"
                    name="keterangan"
                    placeholder="Contoh: Makan di McD">
            </div>

            <div class="form-group">
                <label>Jumlah</label>
                <input
                    type="number"
                    name="jumlah"
                    placeholder="0">
            </div>

        </div>

        <div class="ai-card">

            <div class="ai-title">
                Kategori AI
            </div>

            <div class="ai-content">

                <div class="ai-icon" id="aiIcon">
                    💳
                </div>

                <div class="ai-category" id="aiKategori">
                    Lainnya
                </div>

                <small id="aiStatus">
                    Menunggu input...
                </small>

            </div>

        </div>
    </div>

    <div class="btn-wrap">
        <button type="submit" class="btn-submit">
            Simpan
        </button>
    </div>

    </form>

</div>
@endsection

@push('scripts')
<script>
const btnPemasukan   = document.getElementById('btnPemasukan');
const btnPengeluaran = document.getElementById('btnPengeluaran');
const jenisInput     = document.getElementById('jenisInput');
const keteranganInput = document.getElementById('keterangan');
const aiKategori = document.getElementById('aiKategori');
const kategoriInput = document.getElementById('kategoriInput');
const aiStatus = document.getElementById('aiStatus');
const aiIcon = document.getElementById('aiIcon');

btnPemasukan.onclick = () => {
    btnPemasukan.classList.add('active');
    btnPengeluaran.classList.remove('active');
    jenisInput.value = 'Pemasukan';
    detectCategory();
};

btnPengeluaran.onclick = () => {
    btnPengeluaran.classList.add('active');
    btnPemasukan.classList.remove('active');
    jenisInput.value = 'Pengeluaran';
    detectCategory();
};

const categories = {
    "Makanan": [
        "makan","kopi","nasi","ayam","bakso","sushi","pizza","burger",
        "resto","cafe","mcd","kfc","minum","indomie","americano","mie",
        "es","teh","air","jajan","jus","juice","susu","boba",
        "camilan","snack","gorengan"
    ],

    "Transportasi": [
        "grab","gojek","taxi","bus","ojek","bensin","pertalite",
        "bbm","parkir","tol","kereta","pesawat","tiket","travel"
    ],

    "Belanja": [
        "belanja","shop","mall","indomaret","alfamart","baju",
        "sepatu","cushion","skincare","makeup","sabun",
        "shampoo","pasta gigi","pakaian","celana"
    ],

    "Hiburan": [
        "nonton","film","bioskop","game","netflix",
        "spotify","langganan","konser","main","healing"
    ],

    "Kesehatan": [
        "obat","dokter","apotek","vitamin","klinik",
        "rs","rumah sakit","periksa","sehat","medis"
    ],

    "Pendidikan": [
        "buku","kursus","les","sekolah","kuliah","spp",
        "ukk","ukm","tugas","print","fotokopi",
        "skripsi","alat tulis"
    ],

    "Tagihan": [
        "listrik","air","internet","pulsa","wifi",
        "tagihan","token","kos","pdam","bpjs",
        "kuota","paket data"
    ]
    
};

const incomeCategories = {
    "Gaji": ["gaji"],
    "Bonus": ["bonus"],
    "Transfer": ["transfer","kiriman"],
    "Investasi": ["investasi","dividen","bunga"]
};

const icons = {
    "Makanan": "🍔",
    "Transportasi": "🚗",
    "Belanja": "🛍️",
    "Hiburan": "🎮",
    "Kesehatan": "❤️",
    "Pendidikan": "📚",
    "Tagihan": "📄",

    "Gaji": "💰",
    "Bonus": "🎁",
    "Transfer": "🔄",
    "Investasi": "📈",
    "Lainnya": "💳"
};

function detectCategory() {
    console.log(jenisInput.value);

    let text = keteranganInput.value.toLowerCase().trim();

    if (text === "") {
        aiKategori.innerText = "Lainnya";
        aiIcon.innerText = icons["Lainnya"];
        aiStatus.innerText = "Menunggu input...";
        kategoriInput.value = "";
        return;
    }

    if (jenisInput.value === "Pengeluaran") {

        for (const category in categories) {

            for (const keyword of categories[category]) {

                const regex = new RegExp(`\\b${keyword}\\b`, "i");

                if (regex.test(text)) {
                    aiKategori.innerText = category;
                    aiIcon.innerText = icons[category];
                    aiStatus.innerText = "Kategori terdeteksi";
                    kategoriInput.value = category;
                    return;
                }

            }

        }

        aiKategori.innerText = "Lainnya";
        aiIcon.innerText = icons["Lainnya"];
        kategoriInput.value = "Lainnya";
    }
    else {

        for (const category in incomeCategories) {

            for (const keyword of incomeCategories[category]) {
                const regex = new RegExp(`\\b${keyword}\\b`, "i");

                if (regex.test(text)) {
                    aiKategori.innerText = category;
                    aiIcon.innerText = icons[category];
                    aiStatus.innerText = "Kategori terdeteksi";
                    kategoriInput.value = category;
                    return;
                }

            }

        }
        

        aiKategori.innerText = "Lainnya";
        aiIcon.innerText = icons["Lainnya"];
        aiStatus.innerText = "Kategori tidak ditemukan";
        kategoriInput.value = "Lainnya";
    }

}
keteranganInput.addEventListener('input', detectCategory);
</script>
@endpush
