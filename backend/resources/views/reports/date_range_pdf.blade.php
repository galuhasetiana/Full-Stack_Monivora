<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Laporan Keuangan - {{ $start_date_formatted }} s/d {{ $end_date_formatted }}</title>
    <style>
        body {
            font-family: 'Arial', sans-serif;
            font-size: 12px;
            line-height: 1.5;
        }
        .header {
            text-align: center;
            margin-bottom: 30px;
            border-bottom: 2px solid #2E7D32;
            padding-bottom: 10px;
        }
        .header h1 {
            margin: 0;
            color: #2E7D32;
        }
        .header p {
            margin: 5px 0;
            color: #666;
        }
        .period {
            background: #e8f5e9;
            padding: 10px;
            text-align: center;
            font-weight: bold;
            margin-bottom: 20px;
        }
        .summary {
            margin-bottom: 30px;
            background: #f5f5f5;
            padding: 15px;
            border-radius: 8px;
        }
        .summary table {
            width: 100%;
        }
        .summary td {
            padding: 5px;
        }
        .summary .label {
            font-weight: bold;
            width: 40%;
        }
        .summary .value {
            font-weight: bold;
            color: #2E7D32;
        }
        .section-title {
            font-size: 16px;
            font-weight: bold;
            margin: 20px 0 10px 0;
            padding-bottom: 5px;
            border-bottom: 1px solid #ccc;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 20px;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: left;
        }
        th {
            background-color: #2E7D32;
            color: white;
        }
        tr:nth-child(even) {
            background-color: #f9f9f9;
        }
        .category-table {
            width: 48%;
            float: left;
            margin-right: 4%;
        }
        .clearfix::after {
            content: "";
            clear: both;
            display: table;
        }
        .footer {
            text-align: center;
            margin-top: 30px;
            padding-top: 10px;
            border-top: 1px solid #ccc;
            font-size: 10px;
            color: #999;
        }
        .text-right {
            text-align: right;
        }
        .positive {
            color: #2E7D32;
        }
        .negative {
            color: #D32F2F;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>MONIVORA</h1>
        <p>Smart Money, Better Life</p>
        <h2>Laporan Keuangan</h2>
    </div>

    <div class="period">
        Periode: {{ $start_date_formatted }} s/d {{ $end_date_formatted }}
    </div>

    <div class="summary">
        <table>
            <tr>
                <td class="label">Total Pemasukan</td>
                <td class="value positive">Rp {{ number_format($summary['total_income'], 0, ',', '.') }}</td>
                <td class="label">Total Pengeluaran</td>
                <td class="value negative">Rp {{ number_format($summary['total_expense'], 0, ',', '.') }}</td>
            </tr>
            <tr>
                <td class="label">Saldo Akhir</td>
                <td class="value">Rp {{ number_format($summary['balance'], 0, ',', '.') }}</td>
                <td class="label">Total Transaksi</td>
                <td class="value">{{ $summary['total_transactions'] }} transaksi</td>
            </tr>
            <tr>
                <td class="label">Rata-rata per Transaksi</td>
                <td colspan="3">Rp {{ number_format($summary['avg_per_transaction'], 0, ',', '.') }}</td>
            </tr>
        </table>
    </div>

    <div class="clearfix">
        <div class="category-table">
            <div class="section-title">📊 Pengeluaran per Kategori</div>
            <table>
                <thead>
                    <tr>
                        <th>Kategori</th>
                        <th>Jumlah (Rp)</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($expense_by_category as $category)
                    <tr>
                        <td>{{ $category->category }}</td>
                        <td class="text-right">{{ number_format($category->total, 0, ',', '.') }}</td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="2" class="text-center">Tidak ada data</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>

        <div class="category-table">
            <div class="section-title">💰 Pemasukan per Kategori</div>
            <table>
                <thead>
                    <tr>
                        <th>Kategori</th>
                        <th>Jumlah (Rp)</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($income_by_category as $category)
                    <tr>
                        <td>{{ $category->category }}</td>
                        <td class="text-right">{{ number_format($category->total, 0, ',', '.') }}</td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="2" class="text-center">Tidak ada data</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div style="clear: both;"></div>

    <div class="section-title">📋 Detail Transaksi</div>
    <table>
        <thead>
            <tr>
                <th>Tanggal</th>
                <th>Judul</th>
                <th>Kategori</th>
                <th>Tipe</th>
                <th>Jumlah (Rp)</th>
                <th>Saldo Berjalan (Rp)</th>
            </tr>
        </thead>
        <tbody>
            @forelse($transactions as $transaction)
            <tr>
                <td>{{ \Carbon\Carbon::parse($transaction->date)->format('d/m/Y') }}</td>
                <td>{{ $transaction->title }}</td>
                <td>{{ $transaction->category }}</td>
                <td>{{ $transaction->type === 'income' ? 'Pemasukan' : 'Pengeluaran' }}</td>
                <td class="text-right {{ $transaction->type === 'income' ? 'positive' : 'negative' }}">
                    Rp {{ number_format($transaction->amount, 0, ',', '.') }}
                </td>
                <td class="text-right">Rp {{ number_format($transaction->running_balance, 0, ',', '.') }}</td>
            </tr>
            @empty
            <tr>
                <td colspan="6" class="text-center">Tidak ada transaksi dalam periode ini</td>
            </tr>
            @endforelse
        </tbody>
    </table>

    <div class="footer">
        <p>Dokumen ini dihasilkan secara otomatis oleh sistem MONIVORA.</p>
        <p>© {{ date('Y') }} MONIVORA - Smart Money, Better Life</p>
    </div>
</body>
</html>