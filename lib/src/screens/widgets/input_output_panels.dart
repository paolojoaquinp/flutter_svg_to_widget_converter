import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dart_code_viewer2/dart_code_viewer2.dart';

class InputOutputPanels extends StatefulWidget {
  final TextEditingController inputController;
  final TextEditingController outputController;
  final VoidCallback onConvert;

  const InputOutputPanels({
    super.key,
    required this.inputController,
    required this.outputController,
    required this.onConvert,
  });

  @override
  State<InputOutputPanels> createState() => _InputOutputPanelsState();
}

class _InputOutputPanelsState extends State<InputOutputPanels> {
  int _activeTabIndex = 0;

  void _copyToClipboard() {
    if (widget.outputController.text.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: widget.outputController.text));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Copied to clipboard!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.7,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Svg Input Panel
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Svg Input',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: widget.onConvert,
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Convert Code'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 500,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                  ),
                                  child: SizedBox(
                                    width: constraints.maxWidth,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 1,
                                          child: _PanelTab(
                                            label: 'Edit',
                                            isActive: _activeTabIndex == 0,
                                            onTap: () {
                                              setState(() {
                                                _activeTabIndex = 0;
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          flex: 1,
                                          child: _PanelTab(
                                            label: 'Highlighted',
                                            isActive: _activeTabIndex == 1,
                                            onTap: () {
                                              setState(() {
                                                _activeTabIndex = 1;
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          flex: 1,
                                          child: _PanelTab(
                                            label: 'Preview',
                                            isActive: _activeTabIndex == 2,
                                            onTap: () {
                                              setState(() {
                                                _activeTabIndex = 2;
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  thickness: 1,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20.0,
                                    ),
                                    child: _buildInputContent(),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Dart Code Output Panel
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Dart Code Output',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: _copyToClipboard,
                            child: Text(
                              'Copy',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 500,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        padding: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: ListenableBuilder(
                            listenable: widget.outputController,
                            builder: (context, child) {
                              final text = widget.outputController.text;
                              if (text.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(20.0),
                                  child: Text(
                                    '// Tu código Dart generado aparecerá aquí...',
                                    style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 14,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                );
                              }
                              return DartCodeViewer(
                                text,
                                showCopyButton: false,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Center Conversion Button
        Positioned(
          child: GestureDetector(
            onTap: widget.onConvert,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF334155),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputContent() {
    if (_activeTabIndex == 2) {
      // Preview
      return ListenableBuilder(
        listenable: widget.inputController,
        builder: (context, child) {
          final svgData = widget.inputController.text;
          if (svgData.isEmpty) {
            return const Center(
              child: Text(
                'No SVG code to preview',
                style: TextStyle(color: Colors.white38),
              ),
            );
          }
          try {
            return Center(
              child: SvgPicture.string(
                svgData,
                placeholderBuilder: (context) =>
                    const CircularProgressIndicator(),
              ),
            );
          } catch (e) {
            return Center(
              child: Text(
                'Error rendering SVG: $e',
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }
        },
      );
    }

    return TextField(
      controller: widget.inputController,
      maxLines: null,
      readOnly: _activeTabIndex == 1, // Highlighted is readonly for now
      decoration: const InputDecoration(
        hintText: 'Enter your code here...',
        hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
        border: InputBorder.none,
      ),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontFamily: 'monospace',
      ),
    );
  }
}

class _PanelTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _PanelTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white60,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
