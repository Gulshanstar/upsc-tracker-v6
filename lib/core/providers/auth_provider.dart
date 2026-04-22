import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';
import 'supabase_provider.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseProvider).auth.onAuthStateChange;
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = supabase.auth.currentUser;
  
  if (user == null) return null;
  
  try {
    final response = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
        
    if (response == null) {
      final newProfile = UserProfile(id: user.id);
      await supabase.from('profiles').insert(newProfile.toJson());
      return newProfile;
    }
    
    return UserProfile.fromJson(response);
  } catch (e) {
    return null; // Handle error securely
  }
});

class AuthNotifier {
  final Ref ref;
  AuthNotifier(this.ref);

  Future<void> signInWithGoogle() async {
    final supabase = ref.read(supabaseProvider);
    
    // IMPORTANT: To make Native Login work on Android, you MUST provide 
    // the Web Client ID constructed in your Google Cloud Platform credentials.
    await GoogleSignIn.instance.initialize(
      serverClientId: '190210518129-1s9boku7kipj59hnecrh160k7to1b5uj.apps.googleusercontent.com',
    );
    
    final googleUser = await GoogleSignIn.instance.authenticate();
    // authenticate throws or returns user. It generally doesn't return null but we check anyway.

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw 'Missing Native Google Auth Token';
    }

    await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }

  Future<void> signOut() async {
    final supabase = ref.read(supabaseProvider);
    await supabase.auth.signOut();
  }
}

final authNotifierProvider = Provider<AuthNotifier>((ref) => AuthNotifier(ref));
