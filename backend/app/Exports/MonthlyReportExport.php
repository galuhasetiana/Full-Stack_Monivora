<?php

namespace App\Exports;

use App\Models\User;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;
use Maatwebsite\Excel\Concerns\WithStyles;
use PhpOffice\PhpSpreadsheet\Worksheet\Worksheet;

class MonthlyReportExport implements FromCollection, WithHeadings, WithMapping, WithStyles
{
    protected $transactions;
    protected $summary;
    protected $monthName;
    protected $year;

    public function __construct($transactions, $summary, $monthName, $year)
    {
        $this->transactions = $transactions;
        $this->summary = $summary;
        $this->monthName = $monthName;
        $this->year = $year;
    }

    public function collection()
    {
        return $this->transactions;
    }

    public function headings(): array
    {
        return [
            ['LAPORAN KEUANGAN BULANAN'],
            ["Periode: {$this->monthName} {$this->year}"],
            [],
            [
                'Total Pemasukan',
                'Total Pengeluaran',
                'Saldo',
                'Total Transaksi'
            ],
            [
                $this->summary['total_income'],
                $this->summary['total_expense'],
                $this->summary['balance'],
                $this->summary['total_transactions']
            ],
            [],
            ['DETAIL TRANSAKSI'],
            [
                'Tanggal',
                'Judul',
                'Kategori',
                'Tipe',
                'Jumlah (Rp)',
                'Catatan'
            ]
        ];
    }

    public function map($transaction): array
    {
        return [
            $transaction->date,
            $transaction->title,
            $transaction->category,
            $transaction->type === 'income' ? 'Pemasukan' : 'Pengeluaran',
            number_format($transaction->amount, 0, ',', '.'),
            $transaction->note ?? '-'
        ];
    }

    public function styles(Worksheet $sheet)
    {
        return [
            1 => ['font' => ['bold' => true, 'size' => 14]],
            4 => ['font' => ['bold' => true]],
            7 => ['font' => ['bold' => true]],
        ];
    }
}