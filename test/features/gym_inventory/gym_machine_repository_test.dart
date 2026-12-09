import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';

void main() {
  late GymMachineRepository repository;

  GymMachine createMachine({
    String id = 'machine_1',
    String gymId = 'gym_1',
    GymMachineStatus status = GymMachineStatus.active,
  }) {
    return GymMachine(
      id: id,
      gymId: gymId,
      name: 'Bench Press',
      code: id,
      area: 'Strength',
      updatedAt: DateTime(2026, 1, 1),
      status: status,
    );
  }

  setUp(() {
    repository = GymMachineRepository(gymId: 'gym_1');
  });

  tearDown(() {
    repository.dispose();
  });

  test('Yeni makine eklenebilmeli', () {
    expect(repository.addMachine(createMachine()), isTrue);
    expect(repository.totalCount, 1);
  });

  test('Aynı makine iki kez eklenememeli', () {
    repository.addMachine(createMachine());

    expect(repository.addMachine(createMachine()), isFalse);
    expect(repository.totalCount, 1);
  });

  test('Başka salona ait makine eklenememeli', () {
    expect(repository.addMachine(createMachine(gymId: 'gym_2')), isFalse);

    expect(repository.totalCount, 0);
  });

  test('Makine güncellenebilmeli', () {
    repository.addMachine(createMachine());

    expect(
      repository.updateMachine(createMachine(status: GymMachineStatus.faulty)),
      isTrue,
    );

    expect(repository.activeCount, 0);
    expect(repository.unavailableCount, 1);
  });

  test('Makine silinebilmeli', () {
    repository.addMachine(createMachine());

    expect(repository.removeMachine('machine_1'), isTrue);
    expect(repository.totalCount, 0);
  });

  test('Olmayan makine silinememeli', () {
    expect(repository.removeMachine('unknown'), isFalse);
  });

  test('Arızalı ve bakımdaki makineler aktif sayılmamalı', () {
    repository.addMachine(createMachine(id: 'machine_1'));

    repository.addMachine(
      createMachine(id: 'machine_2', status: GymMachineStatus.faulty),
    );

    repository.addMachine(
      createMachine(id: 'machine_3', status: GymMachineStatus.underMaintenance),
    );

    expect(repository.totalCount, 3);
    expect(repository.activeCount, 1);
    expect(repository.unavailableCount, 2);
  });

  test('Değişikliklerde dinleyiciler bilgilendirilmeli', () {
    int notificationCount = 0;

    repository.addListener(() {
      notificationCount++;
    });

    repository.addMachine(createMachine());

    repository.updateMachine(createMachine(status: GymMachineStatus.faulty));

    repository.removeMachine('machine_1');

    expect(notificationCount, 3);
  });

  test('Makine listesi dışarıdan değiştirilememeli', () {
    expect(
      () => repository.machines.add(createMachine()),
      throwsUnsupportedError,
    );
  });
}
