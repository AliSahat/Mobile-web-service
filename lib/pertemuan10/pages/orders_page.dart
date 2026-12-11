import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/order_model.dart';
import '../services/order_service.dart';
import '../toko_buku_page.dart' show formatRupiah, formatTanggal;

const _charcoalBg = Color(0xFF333333);
const _cardBg = Color(0xFF3D3D3D);
const _pillBg = Color(0xFF2A2A2A);
const _border = Color(0xFF4F4F4F);
const _amber = Color(0xFFF59E0B);
const _amberLight = Color(0xFFFCD34D);
const _textPrimary = Color(0xFFF5F5F5);
const _textMuted = Color(0xFFB0B0B0);

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orderService = OrderService();

    return Scaffold(
      backgroundColor: _charcoalBg,
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _amberLight),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Terjadi kesalahan: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 13.5, color: _textMuted),
                ),
              ),
            );
          }

          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: _border),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: _amberLight,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Belum ada riwayat pesanan.\nPesan buku dari tab Katalog untuk melihat transaksi.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: _textMuted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final totalRevenue = orders.fold<int>(
            0,
            (sum, order) => sum + order.totalPrice,
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryStat(
                          label: 'Total Transaksi',
                          value: '${orders.length} pesanan',
                          valueColor: _textPrimary,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: _border,
                      ),
                      Expanded(
                        child: _SummaryStat(
                          label: 'Total Pendapatan',
                          value: formatRupiah(totalRevenue),
                          valueColor: _amber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _OrderCard(order: orders[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            color: _textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.bookTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _pillBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${order.quantity} eks.',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pembeli: ${order.buyerName}',
            style: GoogleFonts.poppins(fontSize: 13, color: _textMuted),
          ),
          const Divider(color: _border, height: 20, thickness: 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${formatRupiah(order.unitPrice)} × ${order.quantity}',
                style: GoogleFonts.poppins(fontSize: 12, color: _textMuted),
              ),
              Text(
                formatRupiah(order.totalPrice),
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: _amberLight,
                ),
              ),
            ],
          ),
          if (order.createdAt != null) ...[
            const SizedBox(height: 6),
            Text(
              formatTanggal(order.createdAt),
              style: GoogleFonts.poppins(fontSize: 11.5, color: _textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
