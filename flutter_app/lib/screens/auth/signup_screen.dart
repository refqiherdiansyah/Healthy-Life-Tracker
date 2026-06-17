import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override State<SignupScreen> createState() => _S();
}
class _S extends State<SignupScreen> {
  final _n=TextEditingController(), _e=TextEditingController(), _p=TextEditingController(), _c=TextEditingController();
  bool _h1=true, _h2=true;

  Future<void> _submit() async {
    if (_n.text.trim().isEmpty || _e.text.trim().isEmpty || _p.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Fill all required fields'), backgroundColor:Colors.red)); return;
    }
    if (_p.text != _c.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Passwords do not match'), backgroundColor:Colors.red)); return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(fullName:_n.text.trim(), email:_e.text.trim(), password:_p.text);
    if (!mounted) return;
    if (ok) Navigator.pushReplacementNamed(context, '/home');
    else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(auth.error??'Failed'), backgroundColor:Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(body: Column(children: [
      Expanded(flex:2, child: Container(width:double.infinity, decoration:const BoxDecoration(gradient:AppColors.backgroundGradient),
        child: SafeArea(child: Padding(padding:const EdgeInsets.fromLTRB(28,40,28,24),
          child: const Text('Create Your\nAccount', style:TextStyle(color:Colors.white, fontSize:34, fontWeight:FontWeight.bold, height:1.2)))))),
      Expanded(flex:6, child: Container(width:double.infinity,
        decoration:const BoxDecoration(gradient:AppColors.cardGradient, borderRadius:BorderRadius.vertical(top:Radius.circular(32))),
        child: SingleChildScrollView(padding:const EdgeInsets.all(28), child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
          _lbl('Full Name *'), _fld(_n, 'Refqi Herdiansyah', TextInputType.name, false, null, null),
          const SizedBox(height:16), _lbl('Phone or Gmail *'), _fld(_e, 'you@gmail.com', TextInputType.emailAddress, false, null, null),
          const SizedBox(height:16), _lbl('Password *'), _fld(_p, '••••••••••', TextInputType.visiblePassword, _h1, ()=>setState(()=>_h1=!_h1), _h1),
          const SizedBox(height:16), _lbl('Confirm Password *'), _fld(_c, '••••••••••', TextInputType.visiblePassword, _h2, ()=>setState(()=>_h2=!_h2), _h2),
          const SizedBox(height:28),
          GradientButton(text: auth.loading ? 'Creating...' : 'SIGN UP', onPressed: auth.loading ? (){}:_submit),
          const SizedBox(height:12),
          Row(mainAxisAlignment:MainAxisAlignment.center, children:[
            const Text('Already have account?', style:TextStyle(color:Colors.white70)),
            TextButton(onPressed:()=>Navigator.pop(context), child:const Text('Sign In', style:TextStyle(color:Colors.white, fontWeight:FontWeight.bold))),
          ]),
        ])))),
    ]));
  }

  Widget _lbl(String t)=>Padding(padding:const EdgeInsets.only(bottom:4), child:Text(t, style:const TextStyle(color:Colors.white, fontWeight:FontWeight.bold, fontSize:15)));
  Widget _fld(TextEditingController c, String hint, TextInputType type, bool? hide, VoidCallback? toggle, bool? obs)=>TextField(
    controller:c, keyboardType:type, obscureText:obs??false, style:const TextStyle(color:Colors.white),
    decoration:InputDecoration(hintText:hint, hintStyle:const TextStyle(color:Colors.white54),
      border:const UnderlineInputBorder(borderSide:BorderSide(color:Colors.white38)),
      enabledBorder:const UnderlineInputBorder(borderSide:BorderSide(color:Colors.white38)),
      focusedBorder:const UnderlineInputBorder(borderSide:BorderSide(color:Colors.white)),
      suffixIcon: toggle!=null ? IconButton(icon:Icon(hide!?Icons.visibility_off:Icons.visibility, color:Colors.white70), onPressed:toggle) : null));
  @override void dispose(){_n.dispose();_e.dispose();_p.dispose();_c.dispose();super.dispose();}
}
