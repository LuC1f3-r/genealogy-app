import 'package:flutter/material.dart';

import 'person_card.dart';

class FamilyBranchList extends StatelessWidget {
  const FamilyBranchList({
    super.key,
    required this.nodes,
    required this.onPersonTap,
  });

  final List<PersonNode> nodes;
  final ValueChanged<PersonNode> onPersonTap;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final person in nodes) person.id: person};
    final children = {
      for (final person in nodes)
        person.id: person.childIds.where(byId.containsKey).toSet(),
    };
    for (final person in nodes) {
      for (final parent in person.parentIds) {
        children[parent]?.add(person.id);
      }
    }
    final spouses = {
      for (final person in nodes)
        person.id: person.allSpouseIds.where(byId.containsKey).toSet(),
    };
    for (final person in nodes) {
      for (final spouse in spouses[person.id]!.toList()) {
        spouses[spouse]!.add(person.id);
      }
    }
    final descendantIds = children.values.expand((ids) => ids).toSet();
    final covered = <String>{};
    final roots = <String>[];

    void visit(String id) {
      if (!covered.add(id)) return;
      covered.addAll(spouses[id]!.where((id) => !descendantIds.contains(id)));
      for (final child in children[id]!) {
        visit(child);
      }
    }

    for (final person in [
      ...nodes.where((p) => !descendantIds.contains(p.id) && p.isSpouseOf == null),
      ...nodes,
    ]) {
      if (covered.contains(person.id)) continue;
      roots.add(person.id);
      visit(person.id);
    }

    Widget branch(String id, Set<String> ancestors) {
      final person = byId[id]!;
      final path = {...ancestors, id};
      final descendants = children[id]!.where((child) => !path.contains(child));
      final partners = spouses[id]!.where((spouse) => spouse != id);
      return _FamilyBranch(
        key: PageStorageKey(path.join('/')),
        person: person,
        partners: partners.map((id) => byId[id]!).toList(),
        childCount: descendants.length,
        buildChildren: () => [
          for (final child in descendants) branch(child, path),
        ],
        onPersonTap: onPersonTap,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      itemCount: roots.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, index) => Card(
        clipBehavior: Clip.antiAlias,
        child: branch(roots[index], const {}),
      ),
    );
  }
}

class _FamilyBranch extends StatelessWidget {
  const _FamilyBranch({
    super.key,
    required this.person,
    required this.partners,
    required this.childCount,
    required this.buildChildren,
    required this.onPersonTap,
  });

  final PersonNode person;
  final List<PersonNode> partners;
  final int childCount;
  final List<Widget> Function() buildChildren;
  final ValueChanged<PersonNode> onPersonTap;

  @override
  Widget build(BuildContext context) {
    if (childCount == 0 && partners.isEmpty) {
      return ListTile(
        title: Text(person.name),
        onTap: () => onPersonTap(person),
      );
    }
    return ExpansionTile(
      title: Text(person.name),
      subtitle: childCount == 0
          ? null
          : Text(childCount == 1 ? '1 child' : '$childCount children'),
      leading: IconButton(
        tooltip: 'View ${person.name}',
        icon: const Icon(Icons.person_outline),
        onPressed: () => onPersonTap(person),
      ),
      children: [
        for (final partner in partners)
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: Text(partner.name),
            subtitle: const Text('Spouse'),
            onTap: () => onPersonTap(partner),
          ),
        ...buildChildren(),
      ],
    );
  }
}
