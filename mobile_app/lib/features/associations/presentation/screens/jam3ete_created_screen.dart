import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_share_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_share_card.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_success_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class Jam3eteCreatedScreen extends ConsumerWidget {
  const Jam3eteCreatedScreen({this.result, super.key});

  final Jam3eteCreationResult? result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Jam3eteCreationSubmissionState creationState = ref.watch(
      jam3eteCreationProvider,
    );

    final Jam3eteCreationResult? creationResult =
        result ?? creationState.result;

    if (creationResult == null) {
      return const _MissingCreationResult();
    }

    final Jam3eteShareState shareState = ref.watch(jam3eteShareProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? popResult) {
        if (didPop) {
          return;
        }

        _goToJam3eteHome(context, ref);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Jam3eteSuccessHeader(
                      jam3eteName: creationResult.name,
                      statusLabel: creationResult.status.label,
                    ),
                    const SizedBox(height: 28),
                    _CreatedSummaryCard(result: creationResult),
                    const SizedBox(height: 20),
                    Jam3eteShareCard(
                      isPrivate: creationResult.isPrivate,
                      joinCode: creationResult.joinCode,
                      isCopying: shareState.isCopying,
                      isCopied: shareState.isCopied,
                      isSharing: shareState.isSharing,
                      onCopy: creationResult.hasPrivateJoinCode
                          ? () {
                              _copyJoinCode(
                                context,
                                ref,
                                creationResult.joinCode!,
                              );
                            }
                          : null,
                      onShare: _canShare(creationResult)
                          ? () {
                              _shareJam3ete(context, ref, creationResult);
                            }
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _NextStepGuidance(isPrivate: creationResult.isPrivate),
                    const SizedBox(height: 14),
                    const _TrainingNotice(),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      key: const Key('go-to-jam3ete-management-button'),
                      onPressed: shareState.isBusy
                          ? null
                          : () {
                              _goToManagement(context, ref, creationResult);
                            },
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Go to Management'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      key: const Key('back-to-jam3ete-home-button'),
                      onPressed: shareState.isBusy
                          ? null
                          : () {
                              _goToJam3eteHome(context, ref);
                            },
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        textStyle: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      child: const Text('Back to Jam3ete Home'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _canShare(Jam3eteCreationResult result) {
    if (result.isPublic) {
      return true;
    }

    return result.hasPrivateJoinCode &&
        (result.privateAccess?.invitationsAvailable ?? false);
  }

  Future<void> _copyJoinCode(
    BuildContext context,
    WidgetRef ref,
    String joinCode,
  ) async {
    final bool wasCopied = await ref
        .read(jam3eteShareProvider.notifier)
        .copyJoinCode(joinCode);

    if (!context.mounted) {
      return;
    }

    final Jam3eteShareState state = ref.read(jam3eteShareProvider);

    _showMessage(
      context,
      wasCopied
          ? 'Jam3ete code copied.'
          : state.errorMessage ?? 'The join code could not be copied.',
      isError: !wasCopied,
    );
  }

  Future<void> _shareJam3ete(
    BuildContext context,
    WidgetRef ref,
    Jam3eteCreationResult result,
  ) async {
    final String text = result.isPrivate
        ? _buildPrivateInvitation(result)
        : _buildPublicInvitation(result);

    final Jam3eteSharePayload payload = Jam3eteSharePayload(
      title: 'Invite to ${result.name}',
      subject: 'Join ${result.name} on DARRA',
      text: text,
      sharePositionOrigin: _calculateShareOrigin(context),
    );

    final bool wasShared = await ref
        .read(jam3eteShareProvider.notifier)
        .shareInvitation(payload);

    if (!context.mounted || wasShared) {
      return;
    }

    final Jam3eteShareState state = ref.read(jam3eteShareProvider);

    _showMessage(
      context,
      state.errorMessage ?? 'The invitation could not be shared.',
      isError: true,
    );
  }

  String _buildPrivateInvitation(Jam3eteCreationResult result) {
    return 'Join "${result.name}" on DARRA using code '
        '${result.joinCode}.\n\n'
        'Open DARRA → Jam3ete → Join by Code.\n\n'
        'Your request will be sent to the owner for approval.';
  }

  String _buildPublicInvitation(Jam3eteCreationResult result) {
    return 'Join "${result.name}" on DARRA.\n\n'
        'Open DARRA → Jam3ete → Public Jam3ete, '
        'then search for "${result.name}".\n\n'
        'Your request will be sent to the owner for approval.';
  }

  Rect? _calculateShareOrigin(BuildContext context) {
    final RenderObject? renderObject = context.findRenderObject();

    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }

    final Offset position = renderObject.localToGlobal(Offset.zero);

    return position & renderObject.size;
  }

  void _goToManagement(
    BuildContext context,
    WidgetRef ref,
    Jam3eteCreationResult result,
  ) {
    ref.read(jam3eteShareProvider.notifier).reset();

    context.go('/associations/${result.associationId}/manage');
  }

  void _goToJam3eteHome(BuildContext context, WidgetRef ref) {
    ref.read(jam3eteShareProvider.notifier).reset();

    context.go('/associations');
  }

  void _showMessage(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? colors.error : colors.inverseSurface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _CreatedSummaryCard extends StatelessWidget {
  const _CreatedSummaryCard({required this.result});

  final Jam3eteCreationResult result;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.fact_check_rounded,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Created Summary',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SummaryRow(label: 'Status', value: result.status.label),
          const Divider(height: 24),
          _SummaryRow(
            label: 'Monthly Contribution',
            value: '${_formatAmount(result.monthlyContributionPerShare)} JOD',
          ),
          const Divider(height: 24),
          _SummaryRow(
            label: 'Available Shares',
            value: result.availableShares.toString(),
          ),
          const Divider(height: 24),
          _SummaryRow(
            label: 'Start Date',
            value: _formatDate(result.startDate),
          ),
        ],
      ),
    );
  }

  static String _formatAmount(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(2);
  }

  static String _formatDate(DateTime date) {
    const List<String> months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _NextStepGuidance extends StatelessWidget {
  const _NextStepGuidance({required this.isPrivate});

  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String title = isPrivate
        ? 'Owner approval is still required'
        : 'Your Jam3ete is now discoverable';

    final String message = isPrivate
        ? 'Share the join code only with people you trust. '
              'Every join request must still be approved by you.'
        : 'Members can find your Jam3ete in the public directory. '
              'Every join request must still be approved by you.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isPrivate ? Icons.shield_outlined : Icons.public_rounded,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.science_outlined,
            size: 21,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'Training mode: all payments and wallet activity '
              'are simulated.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingCreationResult extends StatelessWidget {
  const _MissingCreationResult();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: <Widget>[
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 42,
                      color: colors.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Creation Result Not Available',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'The creation result is no longer available '
                    'on this device. Open Jam3ete Home to view '
                    'your Jam3ete groups.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    key: const Key('missing-result-home-button'),
                    onPressed: () {
                      context.go('/associations');
                    },
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Go to Jam3ete Home'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
