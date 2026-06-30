@extends('layouts.app')

@section('title', 'Edit Transaksi')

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

    <form method="POST" action="{{ route('transaksi.update', $transaksi['id']) }}">
    @csrf
    @method('PUT')

    @php
    $isIncome = $transaksi['type'] == 'income';
@endphp

    <div class="toggle-wrap">
        <button
            type="button"
            id="btnPengeluaran"
            class="toggle-btn {{ !$isIncome ? 'active' : '' }}">
            Pengeluaran
        </button>

        <button
            type="button"
            id="btnPemasukan"
            class="toggle-btn {{ $isIncome ? 'active' : '' }}">
            Pemasukan
        </button>
    </div>

    <input type="hidden"
        name="jenis"
        id="jenisInput"
        value="{{ $isIncome ? 'Pemasukan' : 'Pengeluaran' }}">

    <input
        type="hidden"
        name="kategori"
        id="kategoriInput"
        value="{{ old('kategori', $transaksi['category']) }}">

    <div class="form-layout">

        <div class="form-left">

            <div class="form-group">
                <label>Tanggal</label>
                <input
                    type="date"
                    name="tanggal"
                    value="{{ old('tanggal', date('Y-m-d', strtotime($transaksi['date']))) }}">
            </div>

            <div class="form-group">
                <label>Keterangan</label>
                <input
                    type="text"
                    id="keterangan"
                    name="keterangan"
                    value="{{ old('keterangan', $transaksi['title']) }}">
            </div>

            <div class="form-group">
                <label>Jumlah</label>
                <input
                    type="number"
                    name="jumlah"
                    value="{{ old('jumlah', $transaksi['amount']) }}">
            </div>

        </div>

        <div class="ai-card">

            <div class="ai-title">
                Kategori Dari AI:
            </div>

            <div class="ai-content">

                <div class="ai-icon" id="aiIcon">
                    💳
                </div>

                <div id="aiKategori" class="ai-category">
                    {{ old('kategori', $transaksi['category']) }}
                </div>

            </div>

            <div class="ai-footer">
                Apakah Sudah Sesuai?
                <a href="#">Belum</a>
            </div>

        </div>

    </div>

    <div class="btn-wrap">
        <button type="submit" class="btn-submit">
            Perbarui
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
const aiIcon = document.getElementById('aiIcon');
const kategoriInput = document.getElementById('kategoriInput');



btnPemasukan.onclick = () => {
    btnPemasukan.classList.add('active');
    btnPengeluaran.classList.remove('active');
    jenisInput.value = 'Pemasukan';
};
btnPengeluaran.onclick = () => {
    btnPengeluaran.classList.add('active');
    btnPemasukan.classList.remove('active');
    jenisInput.value = 'Pengeluaran';
};

let debounce;

keteranganInput.addEventListener('input', function () {

    clearTimeout(debounce);

    debounce = setTimeout(async () => {

        const text = this.value.trim();

        if (text.length < 3) return;

        try {

            const response = await fetch('/detect-category', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-TOKEN':
                        document.querySelector(
                            'input[name="_token"]'
                        ).value
                },
                body: JSON.stringify({
                    title: text,
                    type:
                        jenisInput.value === 'Pemasukan'
                            ? 'income'
                            : 'expense'
                })
            });

            const data = await response.json();

            if (data.success) {

                aiKategori.innerText =
                    data.category;

                kategoriInput.value =
                    data.category;

            }

        } catch (error) {
            console.log(error);
        }

    }, 500);

});
</script>
@endpush
