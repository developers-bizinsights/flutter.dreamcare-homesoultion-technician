import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:biz_homecare_technician/core/network/api_client.dart';
import 'package:biz_homecare_technician/core/network/api_result.dart';
import 'package:biz_homecare_technician/screens/splash/model/branding_model.dart';
import 'package:biz_homecare_technician/utils/constants.dart';
import 'package:biz_homecare_technician/utils/session_manager.dart';
import 'package:biz_homecare_technician/utils/AppPrefs.dart';

part 'splash_event.dart';
part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final ApiClient apiClient = ApiClient();
  final SessionManager sessionManager = SessionManager();
  String? _logoUrl;
  bool _isTimerStarted = false;

  SplashBloc() : super(SplashInitial()) {
    on<LoadSplash>(_onLoadSplash);
    on<BrandingImageLoaded>(_onBrandingImageLoaded);
  }

  Future<void> _onLoadSplash(
    LoadSplash event,
    Emitter<SplashState> emit,
  ) async {
    final result = await apiClient.get(
      'setting/v1/api_selectbranding',
      fromJson: (json) => BrandingModel.fromJson(json),
    );

    if (result is ApiSuccess<BrandingModel>) {
      final logoPath = result.data.data?.fullLogo ?? '';
      if (logoPath.isNotEmpty) {
        final cleanLogoPath = logoPath.startsWith('/') ? logoPath : '/$logoPath';
        _logoUrl = '$imageBaseURL$cleanLogoPath';
        AppPrefs().setSplashLogoUrl(_logoUrl!);
      } else {
        _logoUrl = AppPrefs().splashLogoUrl;
      }
      emit(SplashLoading(_logoUrl));
      if (_logoUrl == null || _logoUrl!.isEmpty) {
        add(BrandingImageLoaded());
      }
    } else if (result is ApiFailure<BrandingModel>) {
      // If API fails, try to use cached logo if available
      _logoUrl = AppPrefs().splashLogoUrl;
      emit(SplashLoading(_logoUrl));
      if (_logoUrl == null || _logoUrl!.isEmpty) {
        add(BrandingImageLoaded());
      }
    }
  }

  Future<void> _onBrandingImageLoaded(
    BrandingImageLoaded event,
    Emitter<SplashState> emit,
  ) async {
    if (_isTimerStarted) return;
    _isTimerStarted = true;

    await Future.delayed(const Duration(seconds: 3));
    final isLoggedIn = sessionManager.isLogin;
    emit(SplashCompleted(_logoUrl, isLoggedIn));
  }
}
