import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/dimension.dart';
import '../../models/task.dart';
import '../../providers/dimension_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/icon_picker.dart';
import '../../widgets/color_picker.dart';

class DimensionsScreen extends StatefulWidget {
  const DimensionsScreen({super.key});
  @override
  State<DimensionsScreen> createState() => _DimensionsScreenState();
}

class _DimensionsScreenState extends State<DimensionsScreen> {
  int? _selectedDimId;

  @override
  Widget build(BuildContext context) {
    final dimProvider = context.watch<DimensionProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final dims = dimProvider.dimensions;
    final selectedTasks = _selectedDimId != null
        ? taskProvider.tasksByDimension(_selectedDimId!)
        : <Task>[];

    return Scaffold(
      appBar: AppBar(title: const Text('维度管理')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDimension,
        child: const Icon(Icons.add),
      ),
      body: Row(
        children: [
          SizedBox(
            width: 120,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: dims.map((dim) => Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                child: Material(
                  color: _selectedDimId == dim.id
                      ? dim.colorValue.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () =>
                        setState(() => _selectedDimId = dim.id),
                    onLongPress: () => _editDimension(dim),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Icon(dim.iconData,
                              color: dim.colorValue, size: 28),
                          const SizedBox(height: 4),
                          Text(dim.name,
                              style:
                                  const TextStyle(fontSize: 12),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _selectedDimId == null
                ? const Center(child: Text('请选择一个维度'))
                : ListView(
                    padding: const EdgeInsets.all(8),
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text('任务列表',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall),
                          IconButton(
                            icon: const Icon(
                                Icons.add_circle_outline),
                            onPressed: () =>
                                _addTask(_selectedDimId!),
                          ),
                        ],
                      ),
                      ...selectedTasks.map((task) => ListTile(
                            title: Text(task.name),
                            subtitle: Text(
                                '+${task.xpReward} XP / +${task.pointsReward} 积分'),
                            trailing: IconButton(
                              icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () =>
                                  taskProvider
                                      .deleteTask(task.id!),
                            ),
                          )),
                      if (selectedTasks.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('暂无任务，点击右上角添加',
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: Colors.grey)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _editDimension(Dimension dim) {
    final nameCtl = TextEditingController(text: dim.name);
    String icon = dim.icon;
    int color = dim.color;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('编辑维度'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtl,
                  decoration:
                      const InputDecoration(labelText: '名称'),
                ),
                const SizedBox(height: 16),
                Text('选择图标',
                    style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 8),
                IconPicker(
                  selectedIcon: icon,
                  onSelected: (v) => setDialog(() => icon = v),
                ),
                const SizedBox(height: 16),
                Text('选择颜色',
                    style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 8),
                ColorPicker(
                  selectedColor: color,
                  onSelected: (v) => setDialog(() => color = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('取消')),
            FilledButton(
              onPressed: () {
                context.read<DimensionProvider>().updateDimension(
                    dim.copyWith(
                        name: nameCtl.text, icon: icon, color: color));
                Navigator.pop(ctx);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _addDimension() {
    final nameCtl = TextEditingController();
    String icon = 'star';
    int color = 0xFF1976D2;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('添加维度'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtl,
                  decoration:
                      const InputDecoration(labelText: '维度名称'),
                ),
                const SizedBox(height: 16),
                Text('选择图标',
                    style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 8),
                IconPicker(
                  selectedIcon: icon,
                  onSelected: (v) => setDialog(() => icon = v),
                ),
                const SizedBox(height: 16),
                Text('选择颜色',
                    style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 8),
                ColorPicker(
                  selectedColor: color,
                  onSelected: (v) => setDialog(() => color = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('取消')),
            FilledButton(
              onPressed: () {
                if (nameCtl.text.isNotEmpty) {
                  context.read<DimensionProvider>().addDimension(Dimension(
                      name: nameCtl.text,
                      icon: icon,
                      color: color));
                }
                Navigator.pop(ctx);
              },
              child: const Text('添加'),
            ),
          ],
        ),
      ),
    );
  }

  void _addTask(int dimId) {
    final nameCtl = TextEditingController();
    final xpCtl = TextEditingController(text: '10');
    final ptsCtl = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('添加任务'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtl,
                decoration:
                    const InputDecoration(labelText: '任务名称')),
            TextField(
                controller: xpCtl,
                decoration: const InputDecoration(
                    labelText: 'XP 奖励'),
                keyboardType: TextInputType.number),
            TextField(
                controller: ptsCtl,
                decoration: const InputDecoration(
                    labelText: '积分奖励'),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          FilledButton(
            onPressed: () {
              if (nameCtl.text.isNotEmpty) {
                context
                    .read<TaskProvider>()
                    .addTask(Task(
                        dimensionId: dimId,
                        name: nameCtl.text,
                        xpReward: int.tryParse(
                                xpCtl.text) ??
                            10,
                        pointsReward: int.tryParse(
                                ptsCtl.text) ??
                            10));
              }
              Navigator.pop(ctx);
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }
}
