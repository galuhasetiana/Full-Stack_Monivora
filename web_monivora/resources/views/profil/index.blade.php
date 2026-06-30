@extends('layouts.app')

@section('title', 'Profil')

@push('styles')
<style>
    .profil-wrapper {
        max-width: 480px;
        margin: 0 auto;
        padding-top: 10px;
    }

    /* ── JUDUL ── */
    .profil-judul {
        text-align: center;
        font-size: 22px;
        font-weight: 600;
        color: #fff;
        margin-bottom: 35px;
        letter-spacing: 1px;
    }

    /* ── FOTO PROFIL ── */
    .foto-section {
        display: flex;
        flex-direction: column;
        align-items: center;
        margin-bottom: 30px;
    }

    .foto-container {
        position: relative;
        width: 120px;
        height: 120px;
        margin-bottom: 18px;
        cursor: pointer;
    }

    .foto-default {
    width: 120px;
    height: 120px;
    border-radius: 50%;
    border: 3px solid #B87A3A;
    background: #1e293b;
    display: flex;
    justify-content: center;
    align-items: center;
    }

    .foto-default svg {
    width: 72px;
    height: 72px;
    stroke: #fff;
    fill: none;
    stroke-width: 1.8;
    }
    

    .nama-user {
        font-size: 20px;
        font-weight: 700;
        color: #fff;
        text-align: center;
    }

    .email-user {
        font-size: 13px;
        color: #94a3b8;
        text-align: center;
        margin-top: 4px;
    }

    /* ── DIVIDER ── */
    .divider {
        border: none;
        border-top: 1px solid rgba(255,255,255,0.1);
        margin: 25px 0;
    }

    /* ── MENU CARD ── */
    .menu-card {
        background: #2B2B2B;
        border-radius: 22px;
        overflow: hidden;
    }

    .menu-item {
        display: flex;
        align-items: center;
        gap: 18px;
        padding: 20px 24px;
        cursor: pointer;
        transition: background 0.2s;
        text-decoration: none;
        color: #fff;
        border-bottom: 1px solid rgba(255,255,255,0.06);
    }

    .menu-item:last-child { border-bottom: none; }
    .menu-item:hover { background: rgba(184,122,58,0.15); }

    /* Icon bulat gold */
    .menu-icon-wrap {
        width: 50px;
        height: 50px;
        border-radius: 50%;
        background: #B87A3A;
        display: flex;
        justify-content: center;
        align-items: center;
        flex-shrink: 0;
    }

    .menu-icon-wrap svg {
        width: 24px;
        height: 24px;
        stroke: #fff;
        fill: none;
        stroke-width: 1.8;
    }

    .menu-label {
        font-size: 16px;
        font-weight: 500;
    }

    .member-since{
    display:inline-block;
    margin-top:10px;
    padding:6px 12px;
    border-radius:20px;
    background:rgba(184,122,58,.2);
    color:#B87A3A;
    font-size:12px;
    }

    /* Hapus data — warna merah */
    .menu-item.danger .menu-icon-wrap{background:#ef4444;}
    .menu-item.danger .menu-label { color: #ef4444; }
    .menu-item.danger:hover { background: rgba(239,68,68,0.1); }
    .menu-item.danger:hover .menu-label { color: #f87171; }
    .menu-item.danger:hover .menu-icon-wrap { background: #ef4444; }
</style>
@endpush

@section('content')
<div class="profil-wrapper">
    
    @if(session('success'))
        <div style="
            background:#16a34a;
            color:white;
            padding:12px;
            border-radius:10px;
            margin-bottom:15px;
            text-align:center;">
            {{ session('success') }}
        </div>
    @endif

    @if(session('error'))
        <div style="
            background:#dc2626;
            color:white;
            padding:12px;
            border-radius:10px;
            margin-bottom:15px;
            text-align:center;">
            {{ session('error') }}
        </div>
    @endif

    <div class="profil-judul">Akun</div>

    {{-- FOTO & NAMA --}}
    <div class="foto-section">

        {{-- Foto Default --}}
        <div class="foto-container">

            <div class="foto-default">
                <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                    <circle cx="12" cy="8" r="4"/>
                    <path d="M4 20c0-4 3.6-7 8-7s8 3 8 7"/>
                </svg>
            </div>

        </div>

        <div class="nama-user">{{ session('user.name') }}</div>

        <div class="email-user">
            {{ session('user.email') }}
        </div>

        <div class="member-since">
            Akun Aktif
        </div>

    </div>


    <hr class="divider">

    {{-- ── MENU ── --}}
    <div class="menu-card">

        {{-- Hapus Semua Data --}}
        <div class="menu-item danger" onclick="konfirmasiHapus()">
            <div class="menu-icon-wrap">
                {{-- Icon trash --}}
                <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                    <polyline points="3 6 5 6 21 6"/>
                    <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/>
                    <path d="M10 11v6M14 11v6"/>
                    <path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"/>
                </svg>
            </div>
            <span class="menu-label">Hapus Semua Data</span>
        </div>

    </div>

    {{-- Form hapus data (tersembunyi, di-submit lewat JS) --}}
    <form method="POST" action="{{ route('profil.hapusData') }}" id="formHapus">
        @csrf
        @method('DELETE')
    </form>

</div>

@endsection

@push('scripts')
<script>
function konfirmasiHapus() {
    if (confirm('Yakin ingin menghapus SEMUA data transaksi? Tindakan ini tidak bisa dibatalkan.')) {
        document.getElementById('formHapus').submit();
    }
}
</script>
@endpush
