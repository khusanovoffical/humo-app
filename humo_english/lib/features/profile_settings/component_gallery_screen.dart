import 'package:flutter/material.dart';
import '../../shared/glass/glass.dart';

/// Hidden debug route (`/debug/gallery`) displaying all Glass components.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  final _textController = TextEditingController();
  bool _toggleValue = true;
  double _sliderValue = 7.5;
  int _selectedChip = 0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: 'Design System Gallery'),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Typography', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Display 32', style: Theme.of(context).textTheme.displaySmall),
                  Text('Title 22', style: Theme.of(context).textTheme.titleLarge),
                  Text('Body 16 — O\'zbekcha / English', style: Theme.of(context).textTheme.bodyLarge),
                  Text('Caption 13', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                GlassChip(
                  label: 'Reading',
                  selected: _selectedChip == 0,
                  onTap: () => setState(() => _selectedChip = 0),
                ),
                GlassChip(
                  label: 'Listening',
                  selected: _selectedChip == 1,
                  onTap: () => setState(() => _selectedChip = 1),
                ),
                GlassChip(
                  label: 'Writing',
                  selected: _selectedChip == 2,
                  onTap: () => setState(() => _selectedChip = 2),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Center(
              child: GlassProgressRing(progress: 0.78, centerLabel: '7.5'),
            ),
            const SizedBox(height: 16),
            GlassTextField(
              controller: _textController,
              hintText: 'Search IELTS words...',
              prefixIcon: Icons.search,
            ),
            const SizedBox(height: 16),
            GlassToggle(
              label: 'Reduce glass effects',
              subtitle: 'Recommended for low-end devices',
              value: _toggleValue,
              onChanged: (v) => setState(() => _toggleValue = v),
            ),
            const SizedBox(height: 12),
            GlassSlider(
              value: _sliderValue,
              min: 6.0,
              max: 9.0,
              divisions: 6,
              label: _sliderValue.toStringAsFixed(1),
              onChanged: (v) => setState(() => _sliderValue = v),
            ),
            const SizedBox(height: 16),
            GlassButton(
              label: 'Primary Action',
              fullWidth: true,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            GlassButton(
              label: 'Secondary Action',
              variant: GlassButtonVariant.secondary,
              fullWidth: true,
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            GlassButton(
              label: 'Ghost Action',
              variant: GlassButtonVariant.ghost,
              fullWidth: true,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
