import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GeneralNavigator {
  final BuildContext context;
  final Widget page;
  final List<BlocProvider>? blocProviders;

  GeneralNavigator({
    required this.context,
    required this.page,
    this.blocProviders,
  });

  Future<dynamic> navigate() async {
    return await Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => _buildPage()),
    );
  }

  void replaceNavigate() {
    Navigator.of(context).pushReplacement(
      CupertinoPageRoute(
        builder: (context) => _buildPage(),
      ),
    );
  }

  void pushAndRemove() {
    Navigator.pushAndRemoveUntil(
        context,
        CupertinoPageRoute(builder: (context) => _buildPage()),
        (route) => false);
  }

  Future<dynamic> fadeNavigate() {
    return Navigator.push(
      context,
      FadeNavigation(builder: (BuildContext context) => _buildPage()),
    );
  }

  Future<dynamic> navigateFromLeft() async {
    return await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => _buildPage(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-1.0, 0.0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.ease)).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  Future<dynamic> navigateFromRight() async {
    return await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => _buildPage(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.ease)).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  void navigateFromTop() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => _buildPage(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, -1.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  void navigateFromBottom() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => _buildPage(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  Widget _buildPage() {
    if (blocProviders != null) {
      return MultiBlocProvider(
        providers: blocProviders!,
        child: page,
      );
    } else {
      return page;
    }
  }
}

class FadeNavigation<T> extends PageRouteBuilder<T> {
  FadeNavigation({required WidgetBuilder builder})
      : super(
          pageBuilder: (_, __, ___) => builder(_),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

class OnDifferentSide<T> extends CupertinoPageRoute<T> {
  final dynamic offset;
  OnDifferentSide({WidgetBuilder? builder, super.settings, this.offset})
      : super(builder: builder!);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: offset,
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.fastOutSlowIn,
        ),
      ),
      child: child,
    );
  }

  @override
  Duration get transitionDuration => const Duration(milliseconds: 650);
}