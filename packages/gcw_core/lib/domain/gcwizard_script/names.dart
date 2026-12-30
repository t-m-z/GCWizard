/// Alle Funktionen eines Skripts und die Texte von `VERSION` und Verwandten.
library;

import 'functions_codes.dart';
import 'functions_coordinates.dart';
import 'functions_math.dart';
import 'functions_text.dart';
import 'state.dart';

final scriptFunctions = <String, ScriptFunction>{
  ...scriptMathFunctions,
  ...scriptTextFunctions,
  ...scriptCodeFunctions,
  ...scriptCoordinateFunctions,
};

const scriptVersion = r'''

************** GC Wizard Script **************
*                                            *
*    based on the work of Herbert Schildt    *
*      The Art of C, 1991, ©McGraw Hill      *
*                                            *
*    Usage and Enhancement for GC Wizard     *
*    was permitted                           *
*                                            *
*          Version as of 2024.08.07          *
*                                            *
*         for Details see ChangeLog          *
*                                            *
*     Thanks linsty, for serious testing     *
*                                            *
**********************************************
''';

const scriptChangelog = r'''

********* GC Wizard Skript ChangeLog *********
*                                            *
* 2026.11.13 Enhance performance             *
* 2026.11.12 Add SLEEP, BEEP, CHANGELOG      *
* 2026.11.10 Bugfix/Enhance Lists            *
* 2026.09.06 Bugfix WGS84                    *
* 2025.06.08 Bugfix Line numbers DATA        *
* 2024.08.05 Enhance Strings                 *
* 2024.07.20 Bugfix CASE-, &-, ||-Expression *
* 2024.05.23 Bugfix Evaluate Expression      *
* 2023.09.24 Bugfix IF-Statement             *
* 2023.08.10 Basic Version                   *
*                                            *
**********************************************
''';

const scriptLogo = r'''

                                               
                :---------------               
            ----################----           
         ---########################---        
       --+#######.*###################+--      
      -=#######:-#.:####################=-     
    --##########==#######+###*-*#######+=#--   
   --#######--#######=######-+#############-:  
  --##########=-*####=####--###.############-- 
  -#######+#####+-=##=##=-###################- 
 --#############.#####################=######--
 -*########-:::::=###-#*#####################*-
 -*##################----**####:==###########*-
 -*#####.########-=####----=###-:#-##########*-
 --############--####:###-#=-**##############--
  -##########=-######:#####----**############- 
  --#################:###*###----**#########-- 
   :-##########################----**######--  
    --####=######################----**###--   
      -=##############==--#########----*=-     
       --+###########*#.#############----      
        :--########################--:         
            ----################---:           
                ---TB-MW7BPA---:               
                                               ''';
