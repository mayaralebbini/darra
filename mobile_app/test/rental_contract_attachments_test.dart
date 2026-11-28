import 'dart:convert';
import 'dart:typed_data';

import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rental_attachments_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_attachment_viewer_screen.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_attachments_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Valid 1x1 PNG.
final Uint8List pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

Uint8List distinctPng(int seed) {
  // Same signature, different content hash.
  return Uint8List.fromList(<int>[...pngBytes, seed]);
}

final Uint8List jpegBytes = Uint8List.fromList(<int>[
  0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, //
]);

final Uint8List heicBytes = Uint8List.fromList(<int>[
  0x00, 0x00, 0x00, 0x18, //
  ...ascii.encode('ftypheic'),
  0x00, 0x00, 0x00, 0x00,
]);

RentalContractAttachment attachment(String id, int page, {int? revision = 1}) {
  return RentalContractAttachment(
    attachmentId: id,
    revisionNumber: revision,
    pageNumber: page,
    originalFilename: 'page-$page.png',
    mimeType: 'image/png',
    sizeBytes: 100,
    width: 1,
    height: 1,
    uploadedAt: DateTime.utc(2026, 11, 1),
  );
}

class FakePicker implements ContractImagePicker {
  List<PickedContractImageFile> gallery = <PickedContractImageFile>[];
  PickedContractImageFile? camera;
  int galleryCalls = 0;
  int cameraCalls = 0;
  int? lastLimit;

  @override
  Future<List<PickedContractImageFile>> pickFromGallery({
    required int limit,
  }) async {
    galleryCalls += 1;
    lastLimit = limit;
    return gallery.take(limit).toList();
  }

  @override
  Future<PickedContractImageFile?> takePhoto() async {
    cameraCalls += 1;
    return camera;
  }
}

class FakeAttachmentsRepository implements RentalAttachmentsRepository {
  final List<String> uploadKeys = <String>[];
  final List<String> contentRequests = <String>[];
  int failUploadsRemaining = 0;
  int failContentRemaining = 0;
  bool forbidContent = false;
  int _nextId = 0;

  @override
  Future<RentalContractAttachmentList> listAttachments(
    String contractId, {
    int? revisionNumber,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<RentalContractAttachment> uploadAttachment(
    String contractId, {
    required PickedContractImage image,
    required String idempotencyKey,
    String? replaceAttachmentId,
    void Function(double progress)? onProgress,
  }) async {
    uploadKeys.add(idempotencyKey);
    onProgress?.call(0.5);
    await Future<void>.delayed(Duration.zero);

    if (failUploadsRemaining > 0) {
      failUploadsRemaining -= 1;
      throw const ApiFailure(
        type: ApiFailureType.network,
        code: 'NETWORK_UNAVAILABLE',
        message: 'offline',
      );
    }

    _nextId += 1;
    onProgress?.call(1);

    return attachment('server-$_nextId', _nextId, revision: null);
  }

  @override
  Future<void> deleteAttachment(String contractId, String attachmentId) async {}

  @override
  Future<void> reorderAttachments(
    String contractId,
    List<String> attachmentIds,
  ) async {}

  @override
  Future<Uint8List> getAttachmentContent(
    String contractId,
    String attachmentId,
  ) async {
    contentRequests.add(attachmentId);

    if (forbidContent) {
      throw const ApiFailure(
        type: ApiFailureType.forbidden,
        code: 'RENTAL_ATTACHMENT_FORBIDDEN',
        message: 'forbidden',
      );
    }

    if (failContentRemaining > 0) {
      failContentRemaining -= 1;
      throw const ApiFailure(
        type: ApiFailureType.network,
        code: 'NETWORK_UNAVAILABLE',
        message: 'offline',
      );
    }

    return pngBytes;
  }
}

PickedContractImageFile file(Uint8List bytes, [String name = 'page.png']) {
  return PickedContractImageFile(bytes: bytes, name: name);
}

Widget host({
  required Widget child,
  required FakePicker picker,
  required FakeAttachmentsRepository repository,
  Locale locale = const Locale('en'),
  ProviderContainer? container,
}) {
  final Widget app = MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }

  return ProviderScope(
    overrides: [
      contractImagePickerProvider.overrideWithValue(picker),
      rentalAttachmentsRepositoryProvider.overrideWithValue(repository),
    ],
    child: app,
  );
}

void main() {
  group('client-side image checks', () {
    test('detects formats from content and explains rejections', () {
      expect(
        checkPickedContractImage(pngBytes, 'a.png').image?.mimeType,
        'image/png',
      );
      expect(
        checkPickedContractImage(jpegBytes, 'IMG_1.JPG').image?.mimeType,
        'image/jpeg',
      );
      expect(
        checkPickedContractImage(heicBytes, 'IMG_1.HEIC').problem,
        PickedContractImageProblem.heic,
      );
      expect(
        checkPickedContractImage(
          Uint8List.fromList(utf8.encode('%PDF-1.7')),
          'contract.png',
        ).problem,
        PickedContractImageProblem.unsupported,
      );

      final Uint8List big = Uint8List(
        RentalContractAttachmentRules.maxFileSizeBytes + 1,
      )..setRange(0, pngBytes.length, pngBytes);

      expect(
        checkPickedContractImage(big, 'big.png').problem,
        PickedContractImageProblem.tooLarge,
      );
    });

    test('decodes ordered server pages and tolerates older payloads', () {
      final List<RentalContractAttachment> pages =
          RentalContractAttachment.listFromJson(<Object?>[
            <String, Object?>{
              'attachmentId': 'b',
              'revisionNumber': 2,
              'pageNumber': 2,
              'uploadedAt': '2026-11-01T10:00:00.000Z',
            },
            <String, Object?>{
              'attachmentId': 'a',
              'revisionNumber': 2,
              'pageNumber': 1,
              'uploadedAt': '2026-11-01T10:00:00.000Z',
            },
          ]);

      expect(
        pages.map((RentalContractAttachment p) => p.attachmentId),
        <String>['a', 'b'],
      );
      expect(RentalContractAttachment.listFromJson(null), isEmpty);
      expect(
        RentalAttachmentEditMode.parse('LOCKED_FOR_REVIEW'),
        RentalAttachmentEditMode.lockedForReview,
      );
      expect(RentalAttachmentEditMode.parse('ANYTHING').canEdit, isFalse);
    });
  });

  group('attachments draft notifier', () {
    late FakeAttachmentsRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeAttachmentsRepository();
      container = ProviderContainer(
        overrides: [
          rentalAttachmentsRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    tearDown(() => container.dispose());

    RentalContractAttachmentsDraftNotifier notifier() =>
        container.read(rentalContractAttachmentsDraftProvider.notifier);

    RentalContractAttachmentsDraftState state() =>
        container.read(rentalContractAttachmentsDraftProvider);

    test('enforces the five page limit and reports rejected files', () {
      notifier().ensureCreateSession();

      final List<String> problems = notifier().addPicked(
        <PickedContractImageFile>[
          for (int i = 0; i < 6; i += 1) file(distinctPng(i)),
        ],
      );

      expect(state().items, hasLength(5));
      expect(problems, <String>['Maximum number of contract images reached.']);
      expect(state().remainingSlots, 0);
    });

    test('reorders, replaces and removes pages before submission', () {
      notifier().ensureCreateSession();
      notifier().addPicked(<PickedContractImageFile>[
        file(distinctPng(1), 'one.png'),
        file(distinctPng(2), 'two.png'),
        file(distinctPng(3), 'three.png'),
      ]);

      List<String> names() => state().items
          .map((ContractImageItem item) => item.local!.filename)
          .toList();

      notifier().move(state().items[2].localId, -2);
      expect(names(), <String>['three.png', 'one.png', 'two.png']);

      notifier().replace(state().items[1].localId, file(jpegBytes, 'new.jpg'));
      expect(names(), <String>['three.png', 'new.jpg', 'two.png']);
      expect(state().items[1].local!.mimeType, 'image/jpeg');

      expect(
        notifier().replace(state().items[0].localId, file(heicBytes, 'x.heic')),
        'HEIC photos are not supported. Choose a JPEG, PNG or WebP image.',
      );

      notifier().remove(state().items[0].localId);
      expect(names(), <String>['new.jpg', 'two.png']);
    });

    test('edit session keeps returned pages and staged uploads in order', () {
      notifier().ensureEditSession(
        'contract-1',
        revisionPages: <RentalContractAttachment>[
          attachment('r1', 1),
          attachment('r2', 2),
        ],
        stagedPages: <RentalContractAttachment>[
          attachment('s1', 1, revision: null),
        ],
      );

      expect(state().orderedAttachmentIds, <String>['r1', 'r2', 's1']);

      notifier().addPicked(<PickedContractImageFile>[file(distinctPng(9))]);
      expect(state().orderedAttachmentIds, isNull);
    });

    test(
      'uploads pending pages, reuses the idempotency key on retry',
      () async {
        notifier().ensureEditSession(
          'contract-1',
          revisionPages: <RentalContractAttachment>[attachment('r1', 1)],
          stagedPages: const <RentalContractAttachment>[],
        );
        notifier().addPicked(<PickedContractImageFile>[file(distinctPng(1))]);

        repository.failUploadsRemaining = 1;

        expect(await notifier().uploadPending('contract-1'), isFalse);
        expect(state().items.last.status, ContractImageUploadStatus.failed);
        expect(
          state().items.last.errorMessage,
          'Upload failed. Please try again.',
        );

        expect(await notifier().uploadPending('contract-1'), isTrue);
        expect(repository.uploadKeys, hasLength(2));
        expect(repository.uploadKeys.toSet(), hasLength(1));
        expect(state().orderedAttachmentIds, <String>['r1', 'server-1']);
      },
    );
  });

  group('post-create upload queue', () {
    test('keeps the created contract and retries only failed pages', () async {
      final FakeAttachmentsRepository repository = FakeAttachmentsRepository()
        ..failUploadsRemaining = 1;
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalAttachmentsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final RentalContractAttachmentsDraftNotifier draft = container.read(
        rentalContractAttachmentsDraftProvider.notifier,
      )..ensureCreateSession();
      draft.addPicked(<PickedContractImageFile>[
        file(distinctPng(1)),
        file(distinctPng(2)),
      ]);

      final List<ContractImageItem> items = draft.takeItemsForNewContract();
      expect(
        container.read(rentalContractAttachmentsDraftProvider).items,
        isEmpty,
      );

      final RentalContractAttachmentUploadsNotifier uploads = container.read(
        rentalContractAttachmentUploadsProvider.notifier,
      );

      expect(await uploads.start('contract-9', items), isFalse);

      RentalContractAttachmentUploadBatch batch = container.read(
        rentalContractAttachmentUploadsProvider,
      )['contract-9']!;
      expect(batch.hasFailures, isTrue);
      expect(batch.uploadedCount, 1);

      expect(await uploads.retry('contract-9'), isTrue);

      batch = container.read(
        rentalContractAttachmentUploadsProvider,
      )['contract-9']!;
      expect(batch.isComplete, isTrue);
      // 2 pages, 1 retry: the retried page reused its original key.
      expect(repository.uploadKeys, hasLength(3));
      expect(repository.uploadKeys.toSet(), hasLength(2));
    });
  });

  group('Contract Attachments editor', () {
    testWidgets('gallery and camera selection preview pages with labels', (
      WidgetTester tester,
    ) async {
      final FakePicker picker = FakePicker()
        ..gallery = <PickedContractImageFile>[
          file(distinctPng(1)),
          file(distinctPng(2)),
        ]
        ..camera = file(jpegBytes, 'camera.jpg');

      await tester.pumpWidget(
        host(
          child: const RentalContractAttachmentsEditor(),
          picker: picker,
          repository: FakeAttachmentsRepository(),
        ),
      );

      expect(find.text('No contract images attached.'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('rental_contract_attachments_gallery_button')),
      );
      await tester.pumpAndSettle();

      expect(picker.lastLimit, 5);
      expect(find.text('2 of 5 pages attached'), findsOneWidget);
      expect(find.text('Page 1'), findsWidgets);
      expect(find.text('Page 2'), findsWidgets);
      expect(find.byType(Image), findsNWidgets(2));

      await tester.tap(
        find.byKey(const Key('rental_contract_attachments_camera_button')),
      );
      await tester.pumpAndSettle();

      expect(picker.cameraCalls, 1);
      expect(find.text('3 of 5 pages attached'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('rental_contract_attachment_remove_0')),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 of 5 pages attached'), findsOneWidget);
    });

    testWidgets('shows a clear message for HEIC and unsupported files', (
      WidgetTester tester,
    ) async {
      final FakePicker picker = FakePicker()
        ..gallery = <PickedContractImageFile>[file(heicBytes, 'IMG_1.HEIC')];

      await tester.pumpWidget(
        host(
          child: const RentalContractAttachmentsEditor(),
          picker: picker,
          repository: FakeAttachmentsRepository(),
        ),
      );

      await tester.tap(
        find.byKey(const Key('rental_contract_attachments_gallery_button')),
      );
      await tester.pump();

      expect(
        find.text(
          'HEIC photos are not supported. Choose a JPEG, PNG or WebP image.',
        ),
        findsOneWidget,
      );
      expect(find.text('No contract images attached.'), findsOneWidget);
    });

    testWidgets('read-only review summary hides editing actions', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          contractImagePickerProvider.overrideWithValue(FakePicker()),
          rentalAttachmentsRepositoryProvider.overrideWithValue(
            FakeAttachmentsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(rentalContractAttachmentsDraftProvider.notifier).addPicked(
        <PickedContractImageFile>[file(distinctPng(1))],
      );

      await tester.pumpWidget(
        host(
          container: container,
          child: const RentalContractAttachmentsEditor(readOnly: true),
          picker: FakePicker(),
          repository: FakeAttachmentsRepository(),
        ),
      );

      expect(find.text('1 of 5 pages attached'), findsOneWidget);
      expect(
        find.byKey(const Key('rental_contract_attachments_gallery_button')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('rental_contract_attachment_remove_0')),
        findsNothing,
      );
    });

    testWidgets('Arabic labels render right-to-left', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          locale: const Locale('ar'),
          child: const RentalContractAttachmentsEditor(),
          picker: FakePicker(),
          repository: FakeAttachmentsRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لم يتم إرفاق صور للعقد.'), findsOneWidget);
      expect(find.text('المعرض'), findsOneWidget);
      expect(find.text('الكاميرا'), findsOneWidget);

      final BuildContext context = tester.element(
        find.byKey(const Key('rental_contract_attachments_editor')),
      );
      expect(Directionality.of(context), TextDirection.rtl);

      // In RTL the gallery button (first child) sits to the right.
      final double galleryX = tester
          .getCenter(
            find.byKey(const Key('rental_contract_attachments_gallery_button')),
          )
          .dx;
      final double cameraX = tester
          .getCenter(
            find.byKey(const Key('rental_contract_attachments_camera_button')),
          )
          .dx;
      expect(galleryX, greaterThan(cameraX));
    });
  });

  group('Attached Contract Images gallery and viewer', () {
    Widget galleryHost(
      FakeAttachmentsRepository repository, {
      Locale locale = const Locale('en'),
    }) {
      return host(
        locale: locale,
        picker: FakePicker(),
        repository: repository,
        child: RentalContractAttachmentsGallery(
          contractId: 'contract-1',
          attachments: <RentalContractAttachment>[
            attachment('a1', 1),
            attachment('a2', 2),
          ],
        ),
      );
    }

    testWidgets('opens a zoomable full-screen viewer and pages through', (
      WidgetTester tester,
    ) async {
      final FakeAttachmentsRepository repository = FakeAttachmentsRepository();

      await tester.pumpWidget(galleryHost(repository));
      await tester.pumpAndSettle();

      expect(find.text('Attached Contract Images'), findsOneWidget);
      expect(find.text('2 of 5 pages attached'), findsOneWidget);
      expect(repository.contentRequests, containsAll(<String>['a1', 'a2']));

      await tester.tap(
        find.byKey(const Key('rental_contract_attachment_a1')).first,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rental_attachment_viewer')), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsWidgets);

      final InteractiveViewer viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer).first,
      );
      expect(viewer.maxScale, greaterThan(1));

      await tester.tap(find.byKey(const Key('rental_attachment_viewer_next')));
      await tester.pumpAndSettle();
      expect(find.text('Page 2 of 2'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('rental_attachment_viewer_previous')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Page 1 of 2'), findsOneWidget);

      // Double tap zooms in; paging is disabled while zoomed.
      await tester.tap(
        find.byKey(const Key('rental_attachment_viewer_zoom')).first,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(
        find.byKey(const Key('rental_attachment_viewer_zoom')).first,
      );
      await tester.pumpAndSettle();

      final PageView pageView = tester.widget<PageView>(
        find.byKey(const Key('rental_attachment_viewer_pages')),
      );
      expect(pageView.physics, isA<NeverScrollableScrollPhysics>());

      await tester.tap(find.byKey(const Key('rental_attachment_viewer_close')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rental_attachment_viewer')), findsNothing);
      expect(find.text('Attached Contract Images'), findsOneWidget);
    });

    testWidgets('shows loading errors with retry', (WidgetTester tester) async {
      final FakeAttachmentsRepository repository = FakeAttachmentsRepository()
        ..failContentRemaining = 2;

      await tester.pumpWidget(galleryHost(repository));
      await tester.pumpAndSettle();

      expect(find.text('The image could not be loaded.'), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('rental_attachment_retry_a1')));
      await tester.pumpAndSettle();

      expect(find.text('The image could not be loaded.'), findsOneWidget);
      expect(
        repository.contentRequests.where((String id) => id == 'a1'),
        hasLength(2),
      );
    });

    testWidgets('explains a permission error without a retry loop', (
      WidgetTester tester,
    ) async {
      final FakeAttachmentsRepository repository = FakeAttachmentsRepository()
        ..forbidContent = true;

      await tester.pumpWidget(galleryHost(repository));
      await tester.pumpAndSettle();

      expect(
        find.text('You do not have permission to view this attachment.'),
        findsNWidgets(2),
      );
      expect(find.byKey(const Key('rental_attachment_retry_a1')), findsNothing);
    });

    testWidgets('Arabic gallery and viewer labels', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        galleryHost(FakeAttachmentsRepository(), locale: const Locale('ar')),
      );
      await tester.pumpAndSettle();

      expect(find.text('صور العقد المرفقة'), findsOneWidget);
      expect(find.text('تم إرفاق 2 من 5 صفحات'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('rental_contract_attachment_a2')).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('صفحة 2 من 2'), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const Key('rental_attachment_viewer'))),
        ),
        TextDirection.rtl,
      );
    });

    testWidgets('empty state when no images were attached', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          picker: FakePicker(),
          repository: FakeAttachmentsRepository(),
          child: const RentalContractAttachmentsGallery(
            contractId: 'contract-1',
            attachments: <RentalContractAttachment>[],
          ),
        ),
      );

      expect(find.text('No contract images attached.'), findsOneWidget);
      expect(find.byType(RentalAttachmentImage), findsNothing);
    });
  });

  group('upload status card', () {
    testWidgets('shows progress, failure and retry for a saved contract', (
      WidgetTester tester,
    ) async {
      final FakeAttachmentsRepository repository = FakeAttachmentsRepository()
        ..failUploadsRemaining = 1;
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalAttachmentsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final RentalContractAttachmentsDraftNotifier draft = container.read(
        rentalContractAttachmentsDraftProvider.notifier,
      )..addPicked(<PickedContractImageFile>[file(distinctPng(1))]);

      await tester.pumpWidget(
        host(
          container: container,
          picker: FakePicker(),
          repository: repository,
          child: const RentalContractAttachmentUploadStatusCard(
            contractId: 'contract-5',
          ),
        ),
      );

      // Not awaited: the fake repository resolves on the test clock.
      container
          .read(rentalContractAttachmentUploadsProvider.notifier)
          .start('contract-5', draft.takeItemsForNewContract())
          .ignore();
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Some contract images failed to upload. Your contract was saved — retry the failed images.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('rental_contract_attachments_upload_progress')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('rental_contract_attachments_retry_failed')),
      );
      await tester.pumpAndSettle();

      expect(find.text('All contract images were uploaded.'), findsOneWidget);
      expect(
        find.byKey(const Key('rental_contract_attachments_retry_failed')),
        findsNothing,
      );
    });
  });

  test('maps backend attachment errors to localized messages', () {
    String message(String code, ApiFailureType type) =>
        contractAttachmentErrorMessage(
          ApiFailure(type: type, code: code, message: 'server'),
        );

    expect(
      message('RENTAL_ATTACHMENT_TOO_LARGE', ApiFailureType.badResponse),
      'The selected image is too large.',
    );
    expect(
      message('RENTAL_ATTACHMENT_LIMIT_REACHED', ApiFailureType.conflict),
      'Maximum number of contract images reached.',
    );
    expect(
      message('RENTAL_ATTACHMENTS_READ_ONLY', ApiFailureType.conflict),
      'Contract attachments are read-only after approval.',
    );
    expect(
      message('RENTAL_REVISION_CONFLICT', ApiFailureType.conflict),
      'A newer contract revision is available.',
    );
    expect(
      message('RENTAL_ATTACHMENT_FORBIDDEN', ApiFailureType.forbidden),
      'You do not have permission to view this attachment.',
    );
  });

  test('viewer pages can hold local or protected images', () {
    final ContractAttachmentViewerPage local =
        ContractAttachmentViewerPage.local(pngBytes);
    const ContractAttachmentViewerPage remote =
        ContractAttachmentViewerPage.remote((
          contractId: 'c',
          attachmentId: 'a',
        ));

    expect(local.bytes, isNotNull);
    expect(remote.remoteKey?.attachmentId, 'a');
  });
}
