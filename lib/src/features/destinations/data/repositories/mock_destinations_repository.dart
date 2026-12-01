import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/destination_city.dart';
import '../../domain/repositories/destinations_repository.dart';

class MockDestinationsRepository implements DestinationsRepository {
  @override
  Future<Either<Failure, List<DestinationCity>>> getDestinations() async {
    return const Right([
      // DestinationCity(
      //   name: 'Barcelona',
      //   imageUrl: 'assets/cities/barcelona.svg',
      // ),
      // DestinationCity(name: 'Berlin', imageUrl: 'assets/cities/berlin.svg'),
      // DestinationCity(name: 'Munich', imageUrl: 'assets/cities/munich.svg'),
      DestinationCity(
        name: 'New York',
        imageUrl: '''
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
        <rect width="120" height="120" rx="16" fill="#E8F1F8" />
        <rect x="22" y="54" width="18" height="41" rx="2" fill="#5C7AEA" />
        <rect x="46" y="34" width="22" height="61" rx="2" fill="#3D56B2" />
        <rect x="56" y="18" width="2" height="16" fill="#14279B" />
        <rect x="74" y="46" width="22" height="49" rx="2" fill="#7895CB" />
        <path d="M0 95 L120 95 L120 120 L0 120 Z" fill="#4A7C59" />
      </svg>
      ''',
      ),
      DestinationCity(
        name: 'Paris',
        imageUrl:
            '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
        <rect width="120" height="120" rx="16" fill="#E6F2FF" />
        <circle cx="92" cy="28" r="10" fill="#FFD166" />
        <path d="M0 95 Q60 85 120 95 L120 120 L0 120 Z" fill="#95D5B2" />
        <path d="M56 22 L64 22 L67 52 L75 82 L84 95 L72 95 L60 74 L48 95 L36 95 L45 82 L53 52 Z" fill="#3D5A80" />
        <rect x="47" y="54" width="26" height="4" rx="2" fill="#293241" />
        <rect x="42" y="72" width="36" height="4" rx="2" fill="#293241" />
        <rect x="59" y="12" width="2" height="12" fill="#293241" />
      </svg>''',
      ),
      DestinationCity(
        name: 'Rome',
        imageUrl: '''
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
        <rect width="120" height="120" rx="16" fill="#FFF0E0" />
        <circle cx="28" cy="28" r="10" fill="#F4A261" />
        <path d="M0 95 L120 95 L120 120 L0 120 Z" fill="#B7B7A4" />
        <path d="M22 95 L22 52 L65 44 L98 62 L98 95 Z" fill="#E07A5F" />
        <rect x="28" y="60" width="8" height="12" rx="4" fill="#FFF0E0" />
        <rect x="42" y="58" width="8" height="12" rx="4" fill="#FFF0E0" />
        <rect x="56" y="56" width="8" height="12" rx="4" fill="#FFF0E0" />
        <rect x="28" y="78" width="8" height="17" rx="4" fill="#FFF0E0" />
        <rect x="42" y="78" width="8" height="17" rx="4" fill="#FFF0E0" />
        <rect x="56" y="78" width="8" height="17" rx="4" fill="#FFF0E0" />
        <rect x="70" y="78" width="8" height="17" rx="4" fill="#FFF0E0" />
      </svg>
      ''',
      ),
      DestinationCity(
        name: 'Tokyo',
        imageUrl: '''
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
        <rect width="120" height="120" rx="16" fill="#EAF4FF" />
        <circle cx="34" cy="34" r="12" fill="#EF476F" />
        <path d="M12 95 L42 54 L72 95 Z" fill="#8D99AE" />
        <path d="M35 64 L42 54 L49 64 L45 66 L42 63 L39 66 Z" fill="#FFFFFF" />
        <path d="M84 24 L88 24 L94 74 L104 95 L94 95 L86 78 L78 95 L68 95 L78 74 Z" fill="#E63946" />
        <rect x="76" y="54" width="20" height="4" fill="#FFFFFF" />
        <rect x="73" y="72" width="26" height="4" fill="#FFFFFF" />
      </svg>
      ''',
      ),
    ]);
  }
}
