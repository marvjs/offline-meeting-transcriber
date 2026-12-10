import 'package:bloc/bloc.dart';

part 'home_state.dart';

// TODO: Remove/Add/Change
class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeState.tabOne);

  void setTab(int selectedTab) {
    switch (selectedTab) {
      case 0:
        return emit(HomeState.tabOne);
      case 1:
        return emit(HomeState.tabTwo);
      case 2:
        return emit(HomeState.tabThree);
    }
  }
}
