import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:printloan/models/user_model.dart';
import 'package:printloan/utils/constants.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _user;
  bool _isLoading = true;
  String? _error;
  bool _isRegistering = false; // Flag para evitar conflicto con listener

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isClient => _user?.role == UserRole.cliente;
  bool get isEmployee => _user?.isEmployee ?? false;
  bool get isAdmin => _user?.role == UserRole.admin;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    // Verificar si hay usuario al inicio
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      await _loadUserData(currentUser.uid);
    }
    _isLoading = false;
    notifyListeners();

    // Escuchar cambios de autenticación
    _auth.authStateChanges().listen((User? firebaseUser) async {
      debugPrint('AuthStateChanges: ${firebaseUser?.uid}');
      
      // Si estamos en proceso de registro, ignorar el listener
      if (_isRegistering) {
        debugPrint('Ignorando authStateChanges durante registro...');
        return;
      }
      
      if (firebaseUser != null && _user == null) {
        await _loadUserData(firebaseUser.uid);
      } else if (firebaseUser == null) {
        _user = null;
      }
      
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      debugPrint('Cargando datos del usuario: $uid');
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();
      
      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
        debugPrint('Usuario cargado: ${_user?.name} - ${_user?.role}');
      } else {
        debugPrint('Documento de usuario no existe en Firestore');
        _user = null;
      }
    } catch (e) {
      debugPrint('Error cargando usuario: $e');
      _error = e.toString();
      _user = null;
    }
  }

  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      debugPrint('Intentando iniciar sesión: $email');

      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        debugPrint('Login exitoso, UID: ${credential.user!.uid}');
        await _loadUserData(credential.user!.uid);
        
        if (_user != null) {
          debugPrint('Usuario cargado correctamente');
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = 'No se encontraron datos del usuario';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code}');
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Error general en login: $e');
      _error = 'Error al iniciar sesión';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    String? company,
    UserRole role = UserRole.cliente,
  }) async {
    try {
      _isLoading = true;
      _isRegistering = true; // Activar flag para ignorar listener
      _error = null;
      notifyListeners();

      debugPrint('=== INICIANDO REGISTRO ===');
      debugPrint('Email: $email');

      // 1. Crear usuario en Firebase Auth
      debugPrint('Paso 1: Creando usuario en Firebase Auth...');
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception('No se pudo crear el usuario');
      }

      debugPrint('Paso 1 completado. UID: ${credential.user!.uid}');
        
      // 2. Crear modelo de usuario
      debugPrint('Paso 2: Creando modelo de usuario...');
      final newUser = UserModel(
        id: credential.user!.uid,
        email: email.trim(),
        name: name.trim(),
        phone: phone.trim(),
        role: role,
        company: company?.trim(),
        createdAt: DateTime.now(),
      );

      // 3. Guardar en Firestore
      debugPrint('Paso 3: Guardando en Firestore...');
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(credential.user!.uid)
          .set(newUser.toFirestore());

      debugPrint('Paso 3 completado. Usuario guardado en Firestore');
      
      // 4. Asignar usuario local
      _user = newUser;
      _isLoading = false;
      _isRegistering = false; // Desactivar flag
      notifyListeners();
      
      debugPrint('=== REGISTRO EXITOSO ===');
      return true;

    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException en registro: ${e.code}');
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      _isRegistering = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Error general en registro: $e');
      _error = 'Error al registrarse: ${e.toString()}';
      _isLoading = false;
      _isRegistering = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _user = null;
      _error = null;
      notifyListeners();
      debugPrint('Sesión cerrada');
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({String? name, String? phone, String? company}) async {
    if (_user == null) return false;

    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name.trim();
      if (phone != null) updates['phone'] = phone.trim();
      if (company != null) updates['company'] = company.trim();

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_user!.id)
          .update(updates);

      _user = _user!.copyWith(
        name: name?.trim() ?? _user!.name,
        phone: phone?.trim() ?? _user!.phone,
        company: company?.trim() ?? _user!.company,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe una cuenta con este correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'invalid-credential':
        return 'Credenciales inválidas.';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este correo.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde.';
      default:
        return 'Error de autenticación. Intenta de nuevo.';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}