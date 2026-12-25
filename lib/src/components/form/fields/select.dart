import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/src/components/form/field.dart';
import 'package:shadcn_ui/src/components/popover.dart';
import 'package:shadcn_ui/src/components/select.dart';
import 'package:shadcn_ui/src/raw_components/portal.dart';
import 'package:shadcn_ui/src/theme/components/decorator.dart';
import 'package:shadcn_ui/src/theme/theme.dart';

class ShadSelectFormField<T> extends ShadFormBuilderField<T> {
  ShadSelectFormField({
    super.id,
    super.key,
    super.onSaved,
    super.forceErrorText,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,

    /// {@macro ShadSelect.selectedOptionBuilder}
    required ShadSelectedOptionBuilder<T> selectedOptionBuilder,

    /// {@macro ShadSelect.options}
    Iterable<Widget>? options,

    /// {@macro ShadSelect.optionsBuilder}
    Widget? Function(BuildContext, int)? optionsBuilder,

    /// {@macro ShadSelect.placeholder}
    Widget? placeholder,

    /// {@macro ShadSelect.closeOnTapOutside}
    bool closeOnTapOutside = true,

    /// {@macro ShadSelect.minWidth}
    double? minWidth,

    /// {@macro ShadSelect.maxWidth}
    double? maxWidth,

    /// {@macro ShadSelect.maxHeight}
    double? maxHeight,

    /// {@macro ShadSelect.decoration}
    ShadDecoration? decoration,

    /// {@macro ShadSelect.trailing}
    Widget? trailing,

    /// {@macro ShadSelect.padding}
    EdgeInsetsGeometry? padding,

    /// {@macro ShadSelect.optionsPadding}
    EdgeInsetsGeometry? optionsPadding,

    /// {@macro ShadSelect.showScrollToTopChevron}
    bool? showScrollToTopChevron,

    /// {@macro ShadSelect.showScrollToBottomChevron}
    bool? showScrollToBottomChevron,

    /// {@macro ShadSelect.scrollController}
    ScrollController? scrollController,

    /// {@macro ShadSelect.anchor}
    ShadAnchorBase? anchor,

    /// {@macro ShadSelect.filter}
    ImageFilter? filter,

    /// {@macro ShadSelect.popoverController}
    ShadPopoverController? popoverController,

    /// {@macro ShadSelect.header}
    Widget? header,

    /// {@macro ShadSelect.footer}
    Widget? footer,

    /// {@macro ShadSelect.allowDeselection}
    bool allowDeselection = false,

    /// {@macro ShadSelect.closeOnSelect}
    bool closeOnSelect = true,

    /// {@macro ShadPopover.groupId}
    Object? groupId,

    /// {@macro ShadSelect.itemCount}
    int? itemCount,

    /// {@macro ShadSelect.shrinkWrap}
    bool? shrinkWrap,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectState<T>;

           return ShadSelect<T>(
             options: options,
             allowDeselection: allowDeselection,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             initialValue: state.initialValue,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             popoverController: popoverController,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             groupId: groupId,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             onPressed: onPressed,
           );
         },
       );

  ShadSelectFormField.withSearch({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.forceErrorText,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    required ShadSelectedOptionBuilder<T> selectedOptionBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    ShadPopoverController? popoverController,

    /// {@macro select.header}
    Widget? header,

    /// {@macro select.footer}
    Widget? footer,
    bool allowDeselection = false,
    bool closeOnSelect = true,

    /// {@macro ShadPopover.groupId}
    Object? groupId,

    /// {@macro ShadSelect.itemCount}
    int? itemCount,

    /// {@macro ShadSelect.shrinkWrap}
    bool? shrinkWrap,

    /// {@macro ShadSelect.controller}
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectState<T>;

           return ShadSelect<T>.withSearch(
             options: options,
             allowDeselection: allowDeselection,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             initialValue: state.initialValue,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             popoverController: popoverController,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             groupId: groupId,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
           );
         },
       );

  ShadSelectFormField.raw({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,
    required ShadSelectVariant variant,
    required ShadSelectedOptionBuilder<T> selectedOptionBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    ShadPopoverController? popoverController,

    /// {@macro select.header}
    Widget? header,

    /// {@macro select.footer}
    Widget? footer,
    bool allowDeselection = false,
    bool closeOnSelect = true,

    /// {@macro ShadPopover.groupId}
    Object? groupId,

    /// {@macro ShadSelect.itemCount}
    int? itemCount,

    /// {@macro ShadSelect.shrinkWrap}
    bool? shrinkWrap,

    /// {@macro ShadSelect.controller}
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,
  }) : assert(
         variant == ShadSelectVariant.primary ||
             variant == ShadSelectVariant.search,
         '''The variant is not supported. Use primary or search or use ShadSelectMultipleFormField instead.''',
       ),
       super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectState<T>;

           return ShadSelect<T>.raw(
             variant: variant,
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionBuilder: selectedOptionBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             initialValue: state.initialValue,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             popoverController: popoverController,
             header: header,
             footer: footer,
             allowDeselection: allowDeselection,
             closeOnSelect: closeOnSelect,
             groupId: groupId,
             itemCount: itemCount,
             shrinkWrap: shrinkWrap,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
           );
         },
       );

  /// {@macro ShadSelect.controller}
  final ShadSelectController<T>? controller;

  @override
  ShadFormBuilderFieldState<ShadSelectFormField<T>, T> createState() =>
      ShadFormBuilderSelectState<T>();
}

class ShadFormBuilderSelectState<T>
    extends ShadFormBuilderFieldState<ShadSelectFormField<T>, T> {
  ShadSelectController<T>? _controller;

  ShadSelectController<T> get controller =>
      widget.controller ??
      (_controller ??= ShadSelectController<T>(
        initialValue: {if (initialValue is T) initialValue as T},
      ));

  @override
  void initState() {
    super.initState();
    // An external controller wins over initialValue, so register its selection
    // as the field and form value.
    if (widget.controller != null) {
      final selection = controller.value.firstOrNull;
      if (value != selection) setValue(selection);
    }
    controller.addListener(onControllerChange);
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    controller.value = value is T ? <T>{value} : <T>{};
  }

  @override
  void dispose() {
    controller.removeListener(onControllerChange);
    _controller?.dispose();
    super.dispose();
  }

  void onControllerChange() {
    if (controller.value.firstOrNull != value) {
      didChange(controller.value.firstOrNull);
    }
  }

  @override
  void didUpdateWidget(covariant ShadSelectFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ShadSelect always receives this field's controller, so it will not
    // apply an initial value itself.
    if (widget.id != oldWidget.id) {
      if (widget.controller == null) {
        // Re-registration stored the form value for the new id on this field.
        // Copy it into the controller this field owns.
        if (controller.value.firstOrNull != value) _setControllerValue(value);
      } else {
        // An external controller keeps its selection. Register that selection
        // under the new id instead of writing the new id's value into it.
        final selection = controller.value.firstOrNull;
        if (value != selection) {
          setValue(selection);
        }
      }
    }

    // initialValue only drives a controller this field created. The resolved
    // initialValue falls back to the form value, so inside a ShadForm a null
    // initialValue keeps that value. Otherwise null is a valid selection when
    // T is nullable, and ignored when it is not, matching ShadSelect.
    if (widget.controller != null ||
        widget.initialValue == oldWidget.initialValue) {
      return;
    }
    final next = initialValue;
    if (next is! T) return;

    // onChanged is not called here: a parent setState inside it would run
    // during build. setValue still writes the registered form value.
    _setControllerValue(next);
    if (value != next) {
      setValue(next);
    }
  }

  // New set so ValueNotifier notifies. The listener is detached because it
  // calls didChange, and the form cannot setState during this update.
  void _setControllerValue(T? next) {
    final updated = next is T ? <T>{next} : <T>{};
    controller.removeListener(onControllerChange);
    controller.value = updated;
    controller.addListener(onControllerChange);
  }

  @override
  void reset() {
    super.reset();
    controller.value = initialValue is T ? <T>{initialValue as T} : <T>{};
  }
}

class ShadSelectMultipleFormField<T> extends ShadFormBuilderField<Set<T>> {
  ShadSelectMultipleFormField({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,
    required ShadSelectedOptionBuilder<List<T>> selectedOptionsBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    ShadPopoverController? popoverController,

    /// {@macro ShadSelect.header}
    Widget? header,

    /// {@macro ShadSelect.footer}
    Widget? footer,
    bool closeOnSelect = true,

    /// {@macro ShadSelect.allowDeselection}
    bool allowDeselection = true,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,

    /// {@macro ShadPopover.groupId}
    Object? groupId,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectMultipleState<T>;

           return ShadSelect<T>.multiple(
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             popoverController: popoverController,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             allowDeselection: allowDeselection,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             onPressed: onPressed,
             groupId: groupId,
           );
         },
       );

  ShadSelectMultipleFormField.withSearch({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,
    required ShadSelectedOptionBuilder<List<T>> selectedOptionsBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    ShadPopoverController? popoverController,

    /// {@macro select.header}
    Widget? header,

    /// {@macro select.footer}
    Widget? footer,
    bool closeOnSelect = true,

    /// {@macro ShadSelect.allowDeselection}
    bool allowDeselection = true,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,

    /// {@macro ShadPopover.groupId}
    Object? groupId,
  }) : super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectMultipleState<T>;

           return ShadSelect<T>.multipleWithSearch(
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             enabled: state.enabled,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxWidth: maxWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             popoverController: popoverController,
             header: header,
             footer: footer,
             closeOnSelect: closeOnSelect,
             allowDeselection: allowDeselection,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
             groupId: groupId,
           );
         },
       );

  ShadSelectMultipleFormField.raw({
    super.id,
    super.key,
    super.onSaved,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    @Deprecated('Use toValueTransformer instead') super.valueTransformer,
    super.toValueTransformer,
    super.fromValueTransformer,
    super.onReset,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.initialValue,
    super.focusNode,
    super.validator,
    super.forceErrorText,
    required ShadSelectVariant variant,
    required ShadSelectedOptionBuilder<List<T>> selectedOptionsBuilder,
    Iterable<Widget>? options,

    /// The builder for the options of the [ShadSelect].
    Widget? Function(BuildContext, int)? optionsBuilder,
    ValueChanged<String>? onSearchChanged,
    Widget? placeholder,
    bool closeOnTapOutside = true,
    double? minWidth,
    double? maxHeight,
    ShadDecoration? decoration,
    Widget? trailing,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? optionsPadding,
    bool? showScrollToTopChevron,
    bool? showScrollToBottomChevron,
    ScrollController? scrollController,
    ShadAnchorBase? anchor,
    ImageFilter? filter,
    Widget? searchDivider,
    Widget? searchInputLeading,
    Widget? searchPlaceholder,
    EdgeInsetsGeometry? searchPadding,
    Widget? search,
    bool? clearSearchOnClose,
    ShadPopoverController? popoverController,

    /// {@macro select.header}
    Widget? header,

    /// {@macro select.footer}
    Widget? footer,
    bool allowDeselection = true,
    bool closeOnSelect = true,
    this.controller,

    /// {@macro ShadSelect.ensureSelectedVisible}
    bool? ensureSelectedVisible,

    /// {@macro ShadSelect.searchFocusNode}
    FocusNode? searchFocusNode,

    /// {@macro ShadSelect.onSearchSubmitted}
    ValueChanged<String>? onSearchSubmitted,

    /// {@macro ShadSelect.onPressed}
    VoidCallback? onPressed,

    /// {@macro ShadPopover.groupId}
    Object? groupId,
  }) : assert(
         variant == ShadSelectVariant.multiple ||
             variant == ShadSelectVariant.multipleWithSearch,
         '''The variant is not supported. Use multiple or multipleWithSearch or use ShadSelectFormField instead.''',
       ),
       super(
         decorationBuilder: (context) =>
             (ShadTheme.of(context).selectTheme.decoration ??
                     const ShadDecoration())
                 .merge(decoration),
         builder: (state) {
           state as ShadFormBuilderSelectMultipleState<T>;

           return ShadSelect<T>.raw(
             variant: variant,
             options: options,
             optionsBuilder: optionsBuilder,
             selectedOptionsBuilder: selectedOptionsBuilder,
             focusNode: state.focusNode,
             placeholder: placeholder,
             enabled: state.enabled,
             onMultipleChanged: state.didChange,
             closeOnTapOutside: closeOnTapOutside,
             anchor: anchor,
             minWidth: minWidth,
             maxHeight: maxHeight,
             decoration: state.decoration,
             trailing: trailing,
             padding: padding,
             optionsPadding: optionsPadding,
             showScrollToTopChevron: showScrollToTopChevron,
             showScrollToBottomChevron: showScrollToBottomChevron,
             scrollController: scrollController,
             filter: filter,
             onSearchChanged: onSearchChanged,
             searchDivider: searchDivider,
             searchInputLeading: searchInputLeading,
             searchPlaceholder: searchPlaceholder,
             searchPadding: searchPadding,
             search: search,
             clearSearchOnClose: clearSearchOnClose,
             popoverController: popoverController,
             header: header,
             footer: footer,
             allowDeselection: allowDeselection,
             closeOnSelect: closeOnSelect,
             controller: state.controller,
             ensureSelectedVisible: ensureSelectedVisible,
             searchFocusNode: searchFocusNode,
             onSearchSubmitted: onSearchSubmitted,
             onPressed: onPressed,
             groupId: groupId,
           );
         },
       );

  /// {@macro ShadSelect.controller}
  final ShadSelectController<T>? controller;

  @override
  ShadFormBuilderFieldState<ShadSelectMultipleFormField<T>, Set<T>>
  createState() => ShadFormBuilderSelectMultipleState<T>();
}

class ShadFormBuilderSelectMultipleState<T>
    extends ShadFormBuilderFieldState<ShadSelectMultipleFormField<T>, Set<T>> {
  ShadSelectController<T>? _controller;

  ShadSelectController<T> get controller =>
      widget.controller ??
      (_controller ??= ShadSelectController<T>(initialValue: initialValue));

  @override
  void initState() {
    super.initState();
    controller.addListener(onControllerChange);
  }

  @override
  void didChange(Set<T>? value) {
    super.didChange(value);
    controller.value = value ?? {};
  }

  @override
  void dispose() {
    controller.removeListener(onControllerChange);
    _controller?.dispose();
    super.dispose();
  }

  void onControllerChange() {
    if (controller.value != value) {
      didChange(controller.value.toSet());
    }
  }

  @override
  void reset() {
    super.reset();
    controller.value = initialValue ?? {};
  }
}
