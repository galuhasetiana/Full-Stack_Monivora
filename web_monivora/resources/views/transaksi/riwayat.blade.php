@extends('layouts.app')

@section('title', 'Riwayat Transaksi')

@push('styles')
<style>
    .section-title {
        margin-bottom: 10px;
        font-size: 14px;
        color: #cbd5e1;
    }

    .trans-item {
        background: #3D3D42;
        padding: 18px;
        border-radius: 30px;
        margin-bottom: 15px;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .trans-left {
        display: flex;
        gap: 15px;
        align-items: center;
    }

    .icon-box {
        width: 45px;
        height: 45px;
        border-radius: 12px;
        background: #3c3e43;
        display: flex;
        justify-content: center;
        align-items: center;
    }

    .icon-img {
        width: 24px;
    }

    .trans-title {
        font-size: 15px;
        color: white;
    }

    .trans-sub {
        font-size: 12px;
        color: #94a3b8;
    }

    .amount {
        font-weight: bold;
        color: white;
    }

    .amount.minus {
        color: #B87A3A;
    }

    .action-wrapper {
        position: relative;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .action-btn {
        cursor: pointer;
        font-size: 20px;
        padding: 5px 10px;
        border-radius: 8px;
    }

    .action-btn:hover {
        background: rgba(255,255,255,.1);
    }

    .dropdown {
        position: absolute;
        right: 0;
        top: 30px;
        background: #1e293b;
        border-radius: 10px;
        overflow: hidden;
        display: none;
        min-width: 120px;
        z-index: 10;
    }

    .dropdown a,
    .dropdown button {
        display: block;
        width: 100%;
        padding: 10px;
        border: none;
        background: none;
        color: white;
        text-align: left;
        cursor: pointer;
        text-decoration: none;
        font-size: 14px;
    }

    .dropdown a:hover,
    .dropdown button:hover {
        background: #B87A3A;
    }

    .search-filter-wrap {
        margin-bottom: 25px;
    }

    .search-box {
        background: #1D1E33;
        border-radius: 16px;
        height: 56px;
        display: flex;
        align-items: center;
        padding: 0 18px;
        margin-bottom: 16px;
    }

    .search-box input {
        flex: 1;
        background: transparent;
        border: none;
        color: white;
        font-size: 16px;
        margin-left: 12px;
    }

    .search-box input:focus {
        outline: none;
    }

    .search-box input::placeholder {
        color: #8A8A99;
    }

    .filter-row {
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .filter-label {
        color: white;
        font-size: 15px;
    }

    .filter-btn {
        border: none;
        border-radius: 12px;
        padding: 10px 20px;
        background: #1D1E33;
        color: #D1D5DB;
        cursor: pointer;
        transition: .3s;
    }

    .filter-btn.active {
        background: #B87A3A;
        color: white;
    }

    .filter-btn:hover {
        opacity: .9;
    }
</style>
@endpush

@section('content')

<div class="search-filter-wrap">

    <div class="search-box">
        <img src="{{ asset('images/IconSearch.png') }}" width="20">

        <input
            type="text"
            id="searchInput"
            placeholder="Cari transaksi...">
    </div>

    <div class="filter-row">

        <span class="filter-label">
            Filter:
        </span>

        <button class="filter-btn active" data-filter="all">
            ✓ Semua
        </button>

        <button class="filter-btn" data-filter="income">
            Pemasukan
        </button>

        <button class="filter-btn" data-filter="expense">
            Pengeluaran
        </button>

    </div>

</div>

@forelse($transaksi as $hari => $items)

    <div class="section-title">
        {{ $hari }}
    </div>

    @foreach($items as $t)

    <div
        class="trans-item"
        data-type="{{ $t['type'] }}"
        data-title="{{ strtolower($t['title']) }}"
    >

        <div class="trans-left">

            <div class="icon-box">
                <img src="{{ asset('images/F&B.png') }}" class="icon-img">
            </div>

            <div>

                <div class="trans-title">
                    {{ $t['type']=='income' ? 'Pemasukan' : 'Pengeluaran' }}
                </div>

                <div class="trans-sub">
                    {{ $t['title'] }}
                </div>

            </div>

        </div>

        <div class="action-wrapper">

            <span class="amount {{ $t['type']=='expense' ? 'minus' : '' }}">
                {{ $t['type']=='income' ? '+' : '-' }}
                Rp {{ number_format($t['amount'],0,',','.') }}
            </span>

            <div class="action-btn" onclick="toggleMenu(this)">
                ⋮
            </div>

            <div class="dropdown">

                <a href="{{ route('transaksi.edit',$t['id']) }}">
                    Edit
                </a>

                <form method="POST"
                    action="{{ route('transaksi.destroy',$t['id']) }}">

                    @csrf
                    @method('DELETE')

                    <button
                        type="submit"
                        onclick="return confirm('Hapus transaksi ini?')">
                        Hapus
                    </button>

                </form>

            </div>

        </div>

    </div>

    @endforeach

@empty

<p style="text-align:center;color:#94a3b8;margin-top:40px;">
    Belum ada riwayat transaksi.
</p>

@endforelse

@endsection

@push('scripts')
<script>

document.addEventListener('click', function(e){

    if(!e.target.closest('.action-wrapper')){
        document.querySelectorAll('.dropdown')
            .forEach(d=>d.style.display='none');
    }

});

function toggleMenu(btn){

    const dropdown = btn.nextElementSibling;

    const open = dropdown.style.display==='block';

    document.querySelectorAll('.dropdown')
        .forEach(d=>d.style.display='none');

    dropdown.style.display = open ? 'none' : 'block';

}

const searchInput = document.getElementById('searchInput');

const filterBtns = document.querySelectorAll('.filter-btn');

let activeFilter = 'all';

function applyFilter(){

    const keyword = searchInput.value.toLowerCase();

    document.querySelectorAll('.trans-item')
    .forEach(item=>{

        const title = item.dataset.title;

        const type = item.dataset.type;

        const matchTitle = title.includes(keyword);

        const matchType =
            activeFilter==='all'
            || activeFilter===type;

        item.style.display =
            (matchTitle && matchType)
            ? 'flex'
            : 'none';

    });

}

searchInput.addEventListener('input', applyFilter);

filterBtns.forEach(btn=>{

    btn.addEventListener('click',()=>{

        filterBtns.forEach(b=>b.classList.remove('active'));

        btn.classList.add('active');

        activeFilter = btn.dataset.filter;

        applyFilter();

    });

});

</script>
@endpush