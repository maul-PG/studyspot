const calculateCapacityPercent = (crowdStatus) => {
  const status = (crowdStatus || "").toLowerCase();
  if (status.includes("penuh")) return 90;
  if (status.includes("ramai")) return 75;
  if (status.includes("sedang")) return 50;
  return 25;
};

const calculateAverageRating = (reviews = []) => {
  if (!reviews.length) return 5.0;
  const sum = reviews.reduce((acc, curr) => acc + curr.rating, 0);
  return Number((sum / reviews.length).toFixed(1));
};

const formatSpotSummary = (spot) => {
  const ratingAvg = calculateAverageRating(spot.reviews);
  const capacityPercent = calculateCapacityPercent(spot.crowdStatus);
  const lastReporter = spot.crowdReports?.[0]?.user?.name;
  const lastUpdatedBy = lastReporter || "Sistem (Verifikasi UPN)";

  const { reviews, crowdReports, ...rest } = spot;
  return {
    ...rest,
    ratingAvg,
    averageRating: ratingAvg,
    rating: ratingAvg,
    reviewCount: reviews?.length || 0,
    capacityPercent,
    lastUpdatedBy,
  };
};

const formatSpotDetail = (spot) => {
  const summary = formatSpotSummary(spot);
  const reviews = (spot.reviews || []).map((r) => ({
    id: r.id,
    rating: r.rating,
    comment: r.comment,
    createdAt: r.createdAt,
    authorName: r.user?.name || "Mahasiswa",
    authorNim: r.user?.nim || "",
    userName: r.user?.name || "Mahasiswa",
    userNim: r.user?.nim || "",
  }));

  return {
    ...summary,
    reviews,
  };
};

module.exports = {
  calculateCapacityPercent,
  calculateAverageRating,
  formatSpotSummary,
  formatSpotDetail,
};
