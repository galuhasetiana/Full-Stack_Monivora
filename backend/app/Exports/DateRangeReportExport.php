<?php

namespace App\Exports;

use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;
use Maatwebsite\Excel\Concerns\WithStyles;
use PhpOffice\PhpSpreadsheet\Worksheet\Worksheet;

class DateRangeReportExport implements FromCollection, WithHeadings, WithMapping, WithStyles
{
    protected $transactions;
    protected $summary;
    protected $startDate;
    protected $endDate;

    public function __construct($transactions, $summary, $startDate, $endDate)
    {
        $this->transactions = $transactions;
        $this->summary = $summary;
        $this->startDate = $startDate;
        $this->endDate = $endDate;
    }

    public function collection()
    {
        return $this->transactions;
    }

    public function headings(): array
    {
        return [
            ['LAPORAN KEUANGAN MONIVORA'],
            ["Periode: {$this->startDate} s/d {$this->endDate}"],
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