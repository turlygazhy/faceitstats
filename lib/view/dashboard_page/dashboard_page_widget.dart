import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dashboard_page_model.dart';
export 'dashboard_page_model.dart';

class DashboardPageWidget extends StatefulWidget {
  const DashboardPageWidget({super.key});

  static String routeName = 'DashboardPage';
  static String routePath = '/dashboardPage';

  @override
  State<DashboardPageWidget> createState() => _DashboardPageWidgetState();
}

class _DashboardPageWidgetState extends State<DashboardPageWidget> {
  late DashboardPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DashboardPageModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Color(0xFF1A1A1A),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // Header
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16.0, 16.0, 16.0, 24.0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Text(
                          'FACEIT STATS',
                          style: FlutterFlowTheme.of(context)
                              .headlineLarge
                              .override(
                                font: GoogleFonts.interTight(
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .headlineLarge
                                      .fontStyle,
                                ),
                                color: Color(0xFFFF6600),
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        SizedBox(height: 8.0),
                        Text(
                          'Выберите раздел',
                          style: FlutterFlowTheme.of(context)
                              .bodyMedium
                              .override(
                                font: GoogleFonts.interTight(
                                  fontWeight: FontWeight.w500,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .fontStyle,
                                ),
                                color: Color(0xFFCCCCCC),
                                letterSpacing: 0.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Navigation Buttons
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      // Friends Button
                      Container(
                        width: double.infinity,
                        height: 120.0,
                        decoration: BoxDecoration(
                          color: Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: Color(0xFF444444),
                            width: 1.0,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed('FriendsPage');
                          },
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Container(
                                  width: 60.0,
                                  height: 60.0,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFF6600).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Icon(
                                    Icons.people,
                                    color: Color(0xFFFF6600),
                                    size: 32.0,
                                  ),
                                ),
                                SizedBox(width: 16.0),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Друзья',
                                        style: FlutterFlowTheme.of(context)
                                            .headlineSmall
                                            .override(
                                              font: GoogleFonts.interTight(
                                                fontWeight: FontWeight.bold,
                                                fontStyle: FlutterFlowTheme.of(context)
                                                    .headlineSmall
                                                    .fontStyle,
                                              ),
                                              color: Color(0xFFFFFFFF),
                                              letterSpacing: 0.5,
                                            ),
                                      ),
                                      SizedBox(height: 4.0),
                                      Text(
                                        'Статистика друзей',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              font: GoogleFonts.interTight(
                                                fontWeight: FontWeight.w400,
                                                fontStyle: FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                              ),
                                              color: Color(0xFFCCCCCC),
                                              letterSpacing: 0.2,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Color(0xFF666666),
                                  size: 20.0,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 16.0),
                      
                      // Voting Button
                      Container(
                        width: double.infinity,
                        height: 120.0,
                        decoration: BoxDecoration(
                          color: Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: Color(0xFF444444),
                            width: 1.0,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            context.pushNamed('MatchDetailsPage');
                          },
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Container(
                                  width: 60.0,
                                  height: 60.0,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFF6600).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                                                     child: Icon(
                                     Icons.analytics,
                                     color: Color(0xFFFF6600),
                                     size: 32.0,
                                   ),
                                ),
                                SizedBox(width: 16.0),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                                                             Text(
                                         'Детали матча',
                                         style: FlutterFlowTheme.of(context)
                                             .headlineSmall
                                             .override(
                                               font: GoogleFonts.interTight(
                                                 fontWeight: FontWeight.bold,
                                                 fontStyle: FlutterFlowTheme.of(context)
                                                     .headlineSmall
                                                     .fontStyle,
                                               ),
                                               color: Color(0xFFFFFFFF),
                                               letterSpacing: 0.5,
                                             ),
                                       ),
                                       SizedBox(height: 4.0),
                                       Text(
                                         'Статистика последнего матча',
                                         style: FlutterFlowTheme.of(context)
                                             .bodyMedium
                                             .override(
                                               font: GoogleFonts.interTight(
                                                 fontWeight: FontWeight.w400,
                                                 fontStyle: FlutterFlowTheme.of(context)
                                                     .bodyMedium
                                                     .fontStyle,
                                               ),
                                               color: Color(0xFFCCCCCC),
                                               letterSpacing: 0.2,
                                             ),
                                       ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Color(0xFF666666),
                                  size: 20.0,
                                ),
                              ],
                            ),
                          ),
                        ),
                                             ),
                       
                       SizedBox(height: 16.0),
                       
                       // Voting Button
                       Container(
                         width: double.infinity,
                         height: 120.0,
                         decoration: BoxDecoration(
                           color: Color(0xFF2A2A2A),
                           borderRadius: BorderRadius.circular(16.0),
                           border: Border.all(
                             color: Color(0xFF444444),
                             width: 1.0,
                           ),
                         ),
                         child: InkWell(
                           onTap: () {
                             context.pushNamed('VotingPage');
                           },
                           child: Padding(
                             padding: EdgeInsets.all(20.0),
                             child: Row(
                               mainAxisSize: MainAxisSize.max,
                               children: [
                                 Container(
                                   width: 60.0,
                                   height: 60.0,
                                   decoration: BoxDecoration(
                                     color: Color(0xFFFF6600).withOpacity(0.2),
                                     borderRadius: BorderRadius.circular(12.0),
                                   ),
                                   child: Icon(
                                     Icons.camera_alt,
                                     color: Color(0xFFFF6600),
                                     size: 32.0,
                                   ),
                                 ),
                                 SizedBox(width: 16.0),
                                 Expanded(
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     mainAxisAlignment: MainAxisAlignment.center,
                                     children: [
                                       Text(
                                         'Голосование',
                                         style: FlutterFlowTheme.of(context)
                                             .headlineSmall
                                             .override(
                                               font: GoogleFonts.interTight(
                                                 fontWeight: FontWeight.bold,
                                                 fontStyle: FlutterFlowTheme.of(context)
                                                     .headlineSmall
                                                     .fontStyle,
                                               ),
                                               color: Color(0xFFFFFFFF),
                                               letterSpacing: 0.5,
                                             ),
                                       ),
                                       SizedBox(height: 4.0),
                                       Text(
                                         'Голосование за карты',
                                         style: FlutterFlowTheme.of(context)
                                             .bodyMedium
                                             .override(
                                               font: GoogleFonts.interTight(
                                                 fontWeight: FontWeight.w400,
                                                 fontStyle: FlutterFlowTheme.of(context)
                                                     .bodyMedium
                                                     .fontStyle,
                                               ),
                                               color: Color(0xFFCCCCCC),
                                               letterSpacing: 0.2,
                                             ),
                                       ),
                                     ],
                                   ),
                                 ),
                                 Icon(
                                   Icons.arrow_forward_ios,
                                   color: Color(0xFF666666),
                                   size: 20.0,
                                 ),
                               ],
                             ),
                           ),
                         ),
                       ),
                     ],
                   ),
                 ),
               ),
             ],
           ),
         ),
       ),
     );
   }
} 