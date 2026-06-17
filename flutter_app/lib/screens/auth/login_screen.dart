import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _S();
}
class _S extends State<LoginScreen> {
  final _e = TextEditingController();
  final _p = TextEditingController();
  bool _hide = true;

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (_e.text.trim().isEmpty || _p.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill all fields'), backgroundColor: Colors.red));
      return;
    }
    final ok = await auth.login(email: _e.text.trim(), password: _p.text);
    if (!mounted) return;
    if (ok) {
      context.read<HabitProvider>()..fetchHabits()..fetchNotifs();
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error ?? 'Login failed'), backgroundColor: Colors.red));
    }
  }

  void _offlineLogin() {
    context.read<AuthProvider>().loginOffline(_e.text.isEmpty ? 'User' : _e.text, _e.text.isEmpty ? 'user@app.com' : _e.text);
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(body: Column(children: [
      Expanded(flex:2, child: Container(width:double.infinity, decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(28,40,28,24),
          child: const Text('Hello\nSign In!', style: TextStyle(color:Colors.white, fontSize:36, fontWeight:FontWeight.bold, height:1.2)))))),
      Expanded(flex:5, child: Container(width:double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Gmail', style: TextStyle(color:Colors.white, fontWeight:FontWeight.bold, fontSize:16)),
          TextField(controller:_e, keyboardType:TextInputType.emailAddress, style:const TextStyle(color:Colors.white),
            decoration: const InputDecoration(hintText:'you@email.com', hintStyle:TextStyle(color:Colors.white54),
              border:UnderlineInputBorder(borderSide:BorderSide(color:Colors.white38)),
              enabledBorder:UnderlineInputBorder(borderSide:BorderSide(color:Colors.white38)),
              focusedBorder:UnderlineInputBorder(borderSide:BorderSide(color:Colors.white)))),
          const SizedBox(height:20),
          const Text('Password', style:TextStyle(color:Colors.white, fontWeight:FontWeight.bold, fontSize:16)),
          TextField(controller:_p, obscureText:_hide, style:const TextStyle(color:Colors.white),
            decoration: InputDecoration(hintText:'••••••••••', hintStyle:const TextStyle(color:Colors.white54),
              border:const UnderlineInputBorder(borderSide:BorderSide(color:Colors.white38)),
              enabledBorder:const UnderlineInputBorder(borderSide:BorderSide(color:Colors.white38)),
              focusedBorder:const UnderlineInputBorder(borderSide:BorderSide(color:Colors.white)),
              suffixIcon:IconButton(icon:Icon(_hide?Icons.visibility_off:Icons.visibility, color:Colors.white70),
                onPressed:()=>setState(()=>_hide=!_hide)))),
          const SizedBox(height:24),
          GradientButton(text: auth.loading ? 'Signing in...' : 'SIGN IN', onPressed: auth.loading ? (){}:_submit,
            icon: auth.loading ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(color:Colors.white,strokeWidth:2)) : null),
          const SizedBox(height:12),
          Center(child: TextButton(onPressed: _offlineLogin,
            child: const Text('Continue without account (offline mode)', style:TextStyle(color:Colors.white70, fontSize:12)))),
          Row(mainAxisAlignment:MainAxisAlignment.end, children: [
            const Text("Don't have account?", style:TextStyle(color:Colors.white70)),
            TextButton(onPressed:()=>Navigator.pushNamed(context,'/signup'),
              child:const Text('Sign up', style:TextStyle(color:Colors.white, fontWeight:FontWeight.bold))),
          ]),
        ])))),
    ]));
  }
  @override void dispose() { _e.dispose(); _p.dispose(); super.dispose(); }
}
