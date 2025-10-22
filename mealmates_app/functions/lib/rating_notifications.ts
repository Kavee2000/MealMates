import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

// Initialize Firebase Admin
admin.initializeApp();

/// Cloud Function to handle rating notifications
/// This function is triggered when a new feedback document is created
/// and sends a notification to the rated user
export const onFeedbackCreated = functions.firestore
    .document('feedback/{feedbackId}')
    .onCreate(async (snap, context) => {
  try {
    const feedbackData = snap.data();
    const feedbackId = context.params.feedbackId;
    
    // Get the rated user's information
    const ratedUserId = feedbackData.feedbackType === 'donor_to_recipient' 
        ? feedbackData.recipientId 
        : feedbackData.donorId;
    const raterName = feedbackData.feedbackType === 'donor_to_recipient'
        ? feedbackData.donorName 
        : feedbackData.recipientName;
    const rating = feedbackData.rating;
    const foodName = feedbackData.foodName;
    
    // Create notification for the rated user
    await admin.firestore().collection('notifications').add({
      userId: ratedUserId,
      type: 'rating_received',
      title: 'You received a new rating!',
      body: `${raterName} rated you ${rating} stars for ${foodName}`,
      data: {
        feedbackId: feedbackId,
        rating: rating,
        raterName: raterName,
        foodName: foodName,
      },
      isRead: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    
    console.log(`Rating notification sent to user ${ratedUserId}`);
    
  } catch (error) {
    console.error('Error sending rating notification:', error);
  }
});

/// Cloud Function to update user rating statistics
/// This function is triggered when a feedback document is created
/// and updates the user's average rating
export const updateUserRatingStats = functions.firestore
    .document('feedback/{feedbackId}')
    .onCreate(async (snap, context) => {
  try {
    const feedbackData = snap.data();
    const ratedUserId = feedbackData.ratedUserId; // Use the ratedUserId field directly
    const newRating = feedbackData.rating;
    
    // Get current user data
    const userDoc = await admin.firestore()
        .collection('users')
        .doc(ratedUserId)
        .get();
    
    if (!userDoc.exists) {
      console.error(`User ${ratedUserId} not found`);
      return;
    }
    
    const userData = userDoc.data();
    const currentRating = userData?.rating || 0.0;
    const currentTotalRatings = userData?.totalRatings || 0;
    
    // Calculate new average rating
    const newTotalRatings = currentTotalRatings + 1;
    const newAverageRating = 
        ((currentRating * currentTotalRatings) + newRating) / newTotalRatings;
    
    // Update user document
    await admin.firestore().collection('users').doc(ratedUserId).update({
      rating: newAverageRating,
      totalRatings: newTotalRatings,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    
    console.log(`Updated rating for user ${ratedUserId}: ${newAverageRating} (${newTotalRatings} ratings)`);
    
  } catch (error) {
    console.error('Error updating user rating stats:', error);
  }
});
