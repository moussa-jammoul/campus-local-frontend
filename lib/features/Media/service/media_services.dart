// ignore_for_file: override_on_non_overriding_member
// Required Notice: Copyright 2026 Moussa Jammoul (https://github.com/moussa-jammoul/campus-local-frontend)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See LICENSE.md in the project root or https://polyformproject.org/licenses/noncommercial/1.0.0 for full terms.
import 'dart:async';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/cloud/domain/media_cloud_domain.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/form.dart';
import 'package:flutterfrontenduniprojectmanager/core/database/local/providersAndForms/media/media_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/log/logger_provider.dart';
import 'package:flutterfrontenduniprojectmanager/core/storage/media/media_management.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/lastSynced/form.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/lastSynced/last_synced_data.dart';
import 'package:flutterfrontenduniprojectmanager/features/Media/service/media_services_domain.dart';
import 'package:logger/logger.dart';

class MediaServices extends Notifier<void> implements MediaServicesDomain {
  late Logger logger;
  

  @override
  void build() {
    logger = ref.read(loggerProvider);
  }
  
  
  
  
  @override
  Future<void> fetchCloudData(
    {
     String? courseUuid , 
     List<String>? fileextention ,
     bool fromAVisiblePageToRenderData = true,//used to check if the refresh come from a page or app startup
     bool isFav = false
    }
    ) async {
  if (FirebaseAuth.instance.currentUser == null) {
    return;
  }

  List<MediaForm>? data;
  try{

  final syncInformation = await ref.read(lastsyncedDataProvider.notifier).readLastSynced();
  

  if (syncInformation == null) {
    logger.i("no sync information found !");
    ///no local sync info yet, this is a brand new device/account, pull everything
    data = await ref.read(mediaCloudProvider.notifier).fetchAllMedia();
   
  } else {
    ///already have some data locally, only pull what's missing since last sync
    logger.i("sync info found ! , ${syncInformation.lastUpdateSynced} ${syncInformation.lastUuidSynced}");
    data = await ref.read(mediaCloudProvider.notifier).syncMedia(
          syncInformation.lastUuidSynced,
          syncInformation.lastUpdateSynced,
        );
  }

  if (data == null || data.isEmpty) {
    logger.i("Data of the media recieved is empty , finishing the process....");
    return;
  }
  
  //updating last synced information
   ref.read(lastsyncedDataProvider.notifier).updateLastSynced(LastSyncedForm(
      lastUpdateSynced: data.last.updatedAt!,
      lastUuidSynced: data.last.uuid!
    ));
  await ref.read(mediaProvider.notifier).addListOfMedia(data , false);
  
  
  if(fromAVisiblePageToRenderData){
  unawaited(refreshDataLocally(courseUuid , fileextention , isFav));
  }
  } catch(e){
    logger.e(e);
  }
  
}

  @override
  Future<void> refreshDataLocally(String? courseUuid , List<String>? fileextention , bool isFav) async {
    
    ref.read(mediaProvider.notifier).resetMediaState();
    await ref.read(mediaProvider.notifier).loadPaginatedMediaForACourse(
          userUid: 
          FirebaseAuth.instance.currentUser!.uid,
          courseUuid: 
          courseUuid,
          limit: 
          30,
          fileextention: 
          fileextention,
          isFav: isFav
        );

    
  }

  @override
  Future<void> readData(String? courseUuid, List<String>? fileextention) async {
    await ref.read(mediaProvider.notifier).loadPaginatedMediaForACourse(
          userUid: 
          FirebaseAuth.instance.currentUser!.uid,
          courseUuid: 
          courseUuid,
          limit: 
          30,
          fileextention: 
          fileextention
        );
  }

  ///we pick the image via this function , and we return the source path to
  ///the caller so we call add media to the target type
  @override
  Future<(String? sourcePath , Uint8List? binary , String? type)?> pickImage(List<String> extentions) async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extentions
    );

    if(result == null){
      return null;
    }
    final sourcePath  = result.path;
    return (sourcePath , await result.readAsBytes() , result.extension?.toLowerCase());
  }
  


  ///note about video types , if a video file type is not supported via the
  ///video player we will use in the app , we will hand the source path to the os app picker 
  ///so the user choose a certain app to open the video with 
  @override
  Future<(String? sourcePath , String? type)?> pickVideo(List<String> type) async {
    final result = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: type,
  );

  if (result == null) return null;   
  return (result.path, result.extension?.toLowerCase());
    
  }
  

  ///similar to video , but we prefere to split them for readable code and understandable one
  @override
  Future<(String? sourcePath, String? type)?> pickFile(List<String> type) async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: type,
    );
    if(result == null) return null;
    return (result.path , result.extension?.toLowerCase());
  
  }
   

  
  @override
  Future<void> deleteMedia(String uuid ) async {
   
    try {
      //local
      final existing = ref.read(mediaProvider)?.firstWhereOrNull((m) => m.uuid == uuid);

      if (existing == null) {
        
        return;
      }
      await ref.read(mediaProvider.notifier).deleteMedia(existing.id!);
      await ref.read(mediaManagmentProvider.notifier).deleteMediaFile(existing.filepath);
      
      


      ///replacing the deleted one with a media , why we need it ? because when a user keep deleting a lot of
      ///media , remember we load paginated data when a user hit the scroll max ,when the user delete specific number
      ///of media ,we will never hit this max and stuck without the able to scroll
      await ref.read(mediaProvider.notifier).loadPaginatedMediaForACourse(
        userUid: 
        existing.userUid,
        courseUuid: 
        existing.courseUuid,
        limit: 
        1,
        fileextention: //loading one
        _returnRelatedMedia(existing.filetype)
      );

      //cloud
      unawaited(
         ref.read(mediaCloudProvider.notifier).deleteMedia(uuid)
      );
      
    } catch (e) {
      throw Error();
    }
  }

  @override
  Future<void> deleteVideoThumbnail(String path) async {
    try{
      await ref.read(mediaManagmentProvider.notifier).deleteMediaFile(path);
    } catch(e){
      throw Error();
    }
    
  }
  

  //small helper so we return related type of media , used inside delete to load
  //a media with the same related type
  List<String> _returnRelatedMedia(String type){
    if(mediaFileFormats.contains(type)){
      return mediaFileFormats;
    }
    else if(mediaVideoFormats.contains(type)){
      return mediaVideoFormats;
    }
    else{
      return mediaImageFormats;
    }

  }
}

final mediaServiceProvider = NotifierProvider<MediaServices,void>((){
  return MediaServices();
});