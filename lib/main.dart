import 'package:firebase_core/firebase_core.dart';
import 'package:group_project_repo/firebase_options.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadcnApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Default values can be modified:
        typography: Typography.geist(

        )
      ),
      home: Scaffold(
        backgroundColor: Color(0xFF0B8261),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              color: Colors.white.withValues(alpha: 0.2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Firebase message
                  Text(
                    'Firebase connected successfully',
                  ).sans.textCenter.underline.x6Large.bold,
                  
                  // Font weight 400
                  Text(
                    'Geist (default): Font weight 400',
                  ).normal.x6Large,

                  // Font weight 600
                  Text(
                    'Geist (default): Font weight 600',
                  ).semiBold.x6Large,

                  // Font weight 400
                  Text(
                    'Public sans: Font weight 400',
                    style: TextStyle(
                      inherit: false, // Required to prevent inheriting shadcn's font package
                      fontFamily: 'PublicSans',
                      fontWeight: FontWeight.w400,
                      fontSize: 64,
                    ),
                  ),

                  // Font weight 600
                  Text(
                    'Public sans: Font weight 600',
                    style: TextStyle(
                      inherit: false,
                      fontFamily: 'PublicSans',
                      fontWeight: FontWeight.w600,
                      fontSize: 64,
                    ),
                  ),

                  // Font weight 400
                  Text(
                    'Poppins: Font weight 400',
                    style: TextStyle(
                      inherit: false,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 64,
                    ),
                  ),

                  // Font weight 600
                  Text(
                    'Poppins: Font weight 600',
                    style: TextStyle(
                      inherit: false,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 64,
                    ),
                  ),

                  Text(
                    'Inter: Font weight 400',
                    style: TextStyle(
                      inherit: false,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      fontSize: 64,
                    ),
                  ),

                  Text(
                    'Inter: Font weight 600',
                    style: TextStyle(
                      inherit: false,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 64,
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
