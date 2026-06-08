const mongoose = require('mongoose');

const movieSchema = new mongoose.Schema({
    title: String,
    description: String,
    tmdbId: Number,
    imdbUrl: String,
    status: String,
    genres: [String],
    collections: [String],
    rating: Number
}, {
    timestamps: true
});

const Movie = mongoose.model('Movie', movieSchema);

module.exports = Movie;