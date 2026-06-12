import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/add_child_wizard_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/children/step_indicator.dart';
import '../widgets/children/wizard_buttons.dart';
import '../widgets/children/child_image_picker.dart';
import '../widgets/children/custom_dropdown_field.dart';
import '../widgets/children/time_picker_field.dart';
import '../widgets/children/work_days_selector.dart';
import '../widgets/shared/loading_widget.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_dimensions.dart';

class AddChildWizardPage extends StatelessWidget {
  final Map<String, dynamic>? editRequest;
  const AddChildWizardPage({super.key, this.editRequest});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddChildWizardProvider>();
    if (editRequest != null && !provider.isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.loadForEdit(editRequest!);
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(provider.isEditMode ? 'تعديل الطلب' : 'إضافة طالب'),
      ),
      body: Column(
        children: [
          StepIndicator(
            currentStep: provider.currentStep,
            totalSteps: AddChildWizardProvider.steps.length,
            stepLabels: AddChildWizardProvider.steps
                .map((s) => s.title)
                .toList(),
          ),
          Expanded(
            child: provider.isLoading
                ? const LoadingWidget(message: 'جاري إرسال الطلب...')
                : Padding(
                    padding: const EdgeInsets.all(AppDimensions.paddingMd),
                    child: _buildStepContent(context, provider),
                  ),
          ),
          WizardButtons(
            isFirstStep: provider.isFirstStep,
            isLastStep: provider.isLastStep,
            canGoNext: provider.validateStep(provider.currentStep),
            isLoading: provider.isLoading,
            onBack: () => provider.previousStep(),
            onNext: () => provider.nextStep(),
            onSubmit: () async {
              final auth = context.read<AuthProvider>();
              final phone = auth.phone;
              final typeId = auth.clientTypeId ?? 1;
              if (phone == null) return;

              final success = provider.isEditMode
                  ? await provider.updateRequest()
                  : await provider.submit(
                      requesterPhone: phone,
                      requesterTypeId: typeId,
                    );
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      provider.isEditMode
                          ? 'تم تحديث الطلب بنجاح'
                          : 'تم إرسال الطلب بنجاح',
                    ),
                  ),
                );
                Navigator.of(context).pop(true);
              } else if (provider.error != null && context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(provider.error!)));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) {
    switch (wizard.currentStep) {
      case 0:
        return _buildTripTypeStep(context, wizard);
      case 1:
        return _buildChildInfoStep(context, wizard);
      case 2:
        return _buildSchoolInfoStep(context, wizard);
      case 3:
        return _buildTimeStep(context, wizard);
      case 4:
        return _buildPlanSelectionStep(context, wizard);
      default:
        return const SizedBox();
    }
  }

  // Step 0: Trip type selection
  Widget _buildTripTypeStep(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'اختر نوع الرحلة',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _tripOption(wizard, 'ذهاب', 'ذهاب فقط', Icons.arrow_forward),
          const SizedBox(height: 12),
          _tripOption(wizard, 'اياب', 'اياب فقط', Icons.arrow_back),
          const SizedBox(height: 12),
          _tripOption(wizard, 'ذهاب وعودة', 'ذهاب وعودة', Icons.swap_horiz),
        ],
      ),
    );
  }

  Widget _tripOption(
    AddChildWizardProvider wizard,
    String value,
    String label,
    IconData icon,
  ) {
    final isSelected = wizard.tripType == value;
    return GestureDetector(
      onTap: () => wizard.setTripType(value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value == 'ذهاب'
                        ? 'من المنزل إلى المدرسة'
                        : value == 'اياب'
                        ? 'من المدرسة إلى المنزل'
                        : 'من والى المدرسة',
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  // Step 1: Child info
  Widget _buildChildInfoStep(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'معلومات الطفل',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          ChildImagePicker(
            imagePath: wizard.childImagePath,
            onPick: () => _showImagePickerOptions(context, wizard),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          TextFormField(
            controller: wizard.fullNameController,
            decoration: InputDecoration(
              labelText: 'اسم الطالب',
              hintText: 'الاسم الكامل',
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          CustomDropdownField<String>(
            label: 'المرحلة الدراسية',
            value: wizard.educationLevelId,
            items: const ['تمهيدي', 'ابتدائي', 'متوسط', 'ثانوي', 'جامعي'],
            itemLabel: (item) => item,
            onChanged: (value) => wizard.setEducationLevel(value),
            hint: 'اختر المرحلة الدراسية',
          ),
        ],
      ),
    );
  }

  // Step 2: School info
  Widget _buildSchoolInfoStep(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'معلومات المؤسسة التعليمية',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          CustomDropdownField<String>(
            label: 'المدينة',
            value: wizard.cityId,
            items: wizard.cities.map((c) => c['id'] as String).toList(),
            itemLabel: (id) {
              final city = wizard.cities
                  .where((c) => c['id'] == id)
                  .firstOrNull;
              return city?['name'] as String? ?? id;
            },
            onChanged: (value) {
              if (value != null) wizard.setCity(value);
            },
            hint: 'اختر المدينة',
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          CustomDropdownField<String>(
            label: 'الحي',
            value: wizard.districtId,
            items: wizard.districts.map((d) => d['id'] as String).toList(),
            itemLabel: (id) {
              final district = wizard.districts
                  .where((d) => d['id'] == id)
                  .firstOrNull;
              return district?['name'] as String? ?? id;
            },
            onChanged: (value) {
              if (value != null) wizard.setDistrict(value);
            },
            hint: 'اختر الحي',
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          CustomDropdownField<String>(
            label: wizard.educationLevelId == 'جامعي' ? 'الجامعة' : 'المدرسة',
            value: wizard.schoolId,
            items: wizard.schools.map((s) => s['id'] as String).toList(),
            itemLabel: (id) {
              final school = wizard.schools
                  .where((s) => s['id'] == id)
                  .firstOrNull;
              return school?['name'] as String? ?? id;
            },
            onChanged: (value) {
              if (value != null) wizard.setSchool(value);
            },
            hint: wizard.educationLevelId == 'جامعي'
                ? 'اختر الجامعة'
                : 'اختر المدرسة',
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickLocation(context, wizard),
                  icon: Icon(
                    Icons.location_on,
                    color: wizard.latitude != null
                        ? AppColors.success
                        : AppColors.primary,
                  ),
                  label: Text(
                    wizard.latitude != null
                        ? 'تم تحديد الموقع'
                        : 'إضافة موقع الالتقاط',
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(
                      color: wizard.latitude != null
                          ? AppColors.success
                          : AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (wizard.locationAddress != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.check, size: 16, color: AppColors.success),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      wizard.locationAddress!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Step 3: Time step
  Widget _buildTimeStep(BuildContext context, AddChildWizardProvider wizard) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أوقات الرحلة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            wizard.tripType == 'ذهاب'
                ? 'سيتم تحديد وقت الذهاب فقط'
                : wizard.tripType == 'اياب'
                ? 'سيتم تحديد وقت العودة فقط'
                : 'سيتم تحديد وقت الذهاب والعودة',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          if (wizard.tripType == 'ذهاب' || wizard.tripType == 'ذهاب وعودة') ...[
            TimePickerField(
              label: 'وقت الحضور (ذهاب)',
              value: wizard.startTime,
              onChanged: (time) => wizard.setStartTime(time),
            ),
            const SizedBox(height: AppDimensions.paddingMd),
          ],
          if (wizard.tripType == 'اياب' || wizard.tripType == 'ذهاب وعودة') ...[
            TimePickerField(
              label: 'وقت الانصراف (عودة)',
              value: wizard.endTime,
              onChanged: (time) => wizard.setEndTime(time),
            ),
            const SizedBox(height: AppDimensions.paddingMd),
          ],
          const Text(
            'أيام الرحلة',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          WorkDaysSelector(
            selectedDays: wizard.selectedDays,
            onToggle: (day) => wizard.toggleDay(day),
          ),
        ],
      ),
    );
  }

  // Step 4: Plan selection
  Widget _buildPlanSelectionStep(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'نوع الاشتراك',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _planOption(
            wizard,
            'شهري',
            'اشتراك شهري',
            '30 يوماً',
            Icons.calendar_month,
          ),
          const SizedBox(height: 12),
          _planOption(
            wizard,
            'ترم',
            'اشتراك ترم',
            'فصل دراسي كامل',
            Icons.calendar_today,
          ),
          const SizedBox(height: 12),
          _planOption(
            wizard,
            'سنوي',
            'اشتراك سنوي',
            'عام دراسي كامل',
            Icons.date_range,
          ),
        ],
      ),
    );
  }

  Widget _planOption(
    AddChildWizardProvider wizard,
    String value,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = wizard.subscriptionType == value;
    return GestureDetector(
      onTap: () => wizard.setSubscriptionType(value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  void _showImagePickerOptions(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اختيار صورة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _imageOption(ctx, wizard, 'camera', Icons.camera_alt, 'كاميرا'),
                _imageOption(
                  ctx,
                  wizard,
                  'gallery',
                  Icons.photo_library,
                  'المعرض',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageOption(
    BuildContext context,
    AddChildWizardProvider wizard,
    String source,
    IconData icon,
    String label,
  ) {
    return GestureDetector(
      onTap: () {
        wizard.setChildImage(
          source == 'camera' ? 'camera_placeholder' : 'gallery_placeholder',
        );
        Navigator.of(context).pop();
      },
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primary, size: 36),
          ),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }

  Future<void> _pickLocation(
    BuildContext context,
    AddChildWizardProvider wizard,
  ) async {
    // Simple input-based location for now
    final latCtl = TextEditingController(
      text: wizard.latitude?.toString() ?? '',
    );
    final lngCtl = TextEditingController(
      text: wizard.longitude?.toString() ?? '',
    );
    final addrCtl = TextEditingController(text: wizard.locationAddress ?? '');

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تحديد موقع الالتقاط'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: addrCtl,
              decoration: const InputDecoration(
                labelText: 'وصف الموقع',
                hintText: 'مثال: تقاطع شارع الملك مع شارع الوزير',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: latCtl,
                    decoration: const InputDecoration(
                      labelText: 'خط العرض',
                      hintText: '24.7136',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: lngCtl,
                    decoration: const InputDecoration(
                      labelText: 'خط الطول',
                      hintText: '46.6753',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final lat = double.tryParse(latCtl.text);
              final lng = double.tryParse(lngCtl.text);
              Navigator.of(
                ctx,
              ).pop({'lat': lat, 'lng': lng, 'address': addrCtl.text});
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result != null) {
      wizard.setLocation(
        result['lat'] as double? ?? 0,
        result['lng'] as double? ?? 0,
        address: result['address'] as String?,
      );
    }
  }
}
