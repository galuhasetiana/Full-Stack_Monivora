@extends('layouts.app')

@section('title', 'Target Harian')

@push('styles')
<style>
    .budget-wrapper{
        max-width:900px;
        margin:0 auto;
    }

    .budget-card{
    background:#2B2B2B;
    border-radius:22px;
    padding:40px;
    min-height:500px;
    }

    .budget-title{
    background:#B87A3A;
    color:white;
    text-align:center;
    padding:18px;
    border-radius:30px;
    font-size:20px;
    font-weight:600;
    margin-bottom:35px;
    }

    .budget-input{
    width:100%;
    height:78px;
    background:#1D1E33;
    border:none;
    border-radius:18px;
    padding:0 20px;
    color:white;
    font-size:18px;
    outline:none;
    }

    .budget-input:focus{
        border:1px solid #B87A3A;
    }

    .budget-content{
    background:#1D1E33;
    border-radius:22px;
    padding:22px;
    min-height:220px;
    }

    .btn-area{
        display:flex;
        justify-content:center;
        margin-top:80px;
    }

    .btn-save{
    width:180px;
    height:58px;
    border:none;
    border-radius:30px;
    background:#B87A3A;
    color:white;
    font-size:18px;
    cursor:pointer;
    transition:.3s;
    }

    .btn-save:hover{
        background:#a86c31;
    }

    .budget-info{
    color:#B87A3A;
    margin-top:18px;
    font-size:15px;
    font-weight:500;
    }
</style>
@endpush

@section('content')

<div class="budget-wrapper">
    <div class="budget-card">

        <div class="budget-title">
            Nominal Target Per Hari
        </div>

        <form action="{{ route('budget.store') }}" method="POST">
            @csrf

            <div class="budget-content">

                <input
                    type="number"
                    name="daily_budget"
                    class="budget-input"
                    placeholder="Rp 75.000"
                    value="{{ $budget }}"
                >

                @if($budget)
                    <div class="budget-info">
                        Target saat ini:
                        Rp {{ number_format($budget,0,',','.') }}
                    </div>
                @endif

            </div>

            <div class="btn-area">
                <button type="submit" class="btn-save">
                    Simpan
                </button>
            </div>

        </form>

    </div>
</div>

@endsection