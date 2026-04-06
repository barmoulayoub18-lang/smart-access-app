import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../logic/providers/slot_provider.dart';

class SlotLockDialog extends StatefulWidget {
  final String slotId;
  final int slotNumber;
  final bool isLocked;
  final VoidCallback onAccessSuccess;

  const SlotLockDialog({
    super.key,
    required this.slotId,
    required this.slotNumber,
    required this.isLocked,
    required this.onAccessSuccess,
  });

  @override
  State<SlotLockDialog> createState() => _SlotLockDialogState();
}

class _SlotLockDialogState extends State<SlotLockDialog> {
  final TextEditingController _passController = TextEditingController();
  bool _isLoading = false;
  String? _localError;

  @override
  void dispose() {
    _passController.dispose();
    super.dispose();
  }

  Future<void> _handleAccess() async {
    final password = _passController.text.trim();

    if (password.isEmpty) {
      setState(() => _localError = "يرجى كتابة كلمة السر");
      return;
    }

    if (password.length < 4) {
      setState(() => _localError = "كلمة السر قصيرة جداً (4 رموز على الأقل)");
      return;
    }

    setState(() {
      _isLoading = true;
      _localError = null;
    });

    // استدعاء المنطق الصارم من الـ Provider
    final success = await context.read<SlotProvider>().accessSlot(
          slotId: widget.slotId,
          password: password,
        );

    if (mounted) {
      if (success) {
        Navigator.pop(context); // إغلاق النافذة
        widget.onAccessSuccess(); // تنفيذ إجراء الدخول (رؤية المحتوى)
      } else {
        setState(() {
          _isLoading = false;
          _localError = context.read<SlotProvider>().errorMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // أيقونة الحالة (قفل أو مفتاح)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: widget.isLocked ? Colors.red.shade50 : Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.isLocked ? Icons.lock_person_rounded : Icons.lock_open_rounded,
                color: widget.isLocked ? Colors.red : Colors.green,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            
            // العنوان
            Text(
              "الخانة رقم ${widget.slotNumber}",
              style: const TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold, 
                fontFamily: 'Almarai'
              ),
            ),
            const SizedBox(height: 10),
            
            // وصف الحالة بصرامة
            Text(
              widget.isLocked 
                  ? "هذه الخانة محجوزة بكلمة سر. أدخل كلمة السر الصحيحة للدخول."
                  : "هذه الخانة فارغة. قم بتعيين كلمة سر خاصة بها لحجزها الآن.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13, 
                color: Colors.grey[600], 
                fontFamily: 'Almarai'
              ),
            ),
            const SizedBox(height: 20),

            // حقل إدخال كلمة السر
            TextField(
              controller: _passController,
              obscureText: true,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecoration(
                hintText: "كلمة السر الخاصة بالبطاقة",
                hintStyle: const TextStyle(fontSize: 14, fontFamily: 'Almarai'),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                errorText: _localError,
                prefixIcon: const Icon(Icons.vpn_key_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 20),

            // أزرار التحكم
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("إلغاء", style: TextStyle(fontFamily: 'Almarai', color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleAccess,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isLocked ? Colors.blue : Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20, width: 20, 
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                          )
                        : Text(
                            widget.isLocked ? "دخول" : "حجز الآن",
                            style: const TextStyle(
                              fontFamily: 'Almarai', 
                              fontWeight: FontWeight.bold, 
                              color: Colors.white
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}