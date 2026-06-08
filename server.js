const express = require('express');

require('dotenv').config();
const mongoose = require('mongoose');
const Movie = require('./models/Movie');

const app = express();
const PORT = 3000;

app.use(express.json());

app.use((req, res, next) => {
    console.log(req.method, req.url);
    next();
});

mongoose.connect(process.env.MONGODB_URI)
    .then(() => {
        console.log('MongoDB Connected');
    })
    .catch((error) => {
        console.log('MongoDB Error:', error);
    });

app.get('/movies', async (req, res) => {

    let query = {};

    if (req.query.status) {
        query.status = req.query.status;
    }

    if (req.query.title) {
        query.title = {
            $regex: req.query.title,
            $options: 'i'
        };
    }

    if (req.query.genre) {
        query.genres = req.query.genre;
    }

    if (req.query.collection) {
        query.collections = req.query.collection;
    }

    let moviesQuery = Movie.find(query);

    if (req.query.sort === 'rating') {
        moviesQuery = moviesQuery.sort({ rating: -1 });
    }

    if (req.query.sort === 'latest') {
        moviesQuery = moviesQuery.sort({ createdAt: -1 });
    }

    const movies = await moviesQuery;

    console.log('Route started');


    console.log('Movies found:', movies.length);

    res.json(movies);

    console.log('Response sent');
    });
app.get('/movies/:id', async (req, res) => {
    console.log('ID RECEIVED:', req.params.id);
    const movie = await Movie.findById(
        req.params.id
    );

    if (!movie) {
        return res.json({
            message: 'Movie not found'
        });
    }

    res.json(movie);
});

app.post('/movies', async (req, res) => {

    const newMovie = {
        status: 'havent_watched',
        genres: [],
        collections: [],
        rating: 0,
        ...req.body
    };

    if (
        !newMovie.title?.trim() ||
        !newMovie.description?.trim()
    ) {
        return res.json({
            message: 'Title and description are required'
        });
    }

    const validStatuses = [
        'havent_watched',
        'watching',
        'completed'
    ];

    if (!validStatuses.includes(newMovie.status)) {
        return res.json({
            message: 'Invalid status'
        });
    }

    if (newMovie.rating < 0 || newMovie.rating > 10) {
        return res.json({
            message: 'Rating must be between 0 and 10'
        });
    }

    const movie = await Movie.create(newMovie);

    res.json({
        message: 'Movie added successfully',
        movie
    });
});

app.put('/movies/:id', async (req, res) => {

    const updatedData = req.body;

    const movie = await Movie.findByIdAndUpdate(
        req.params.id,
        updatedData,
        { new: true }
    );

    if (!movie) {
        return res.json({
            message: 'Movie not found'
        });
    }

    res.json({
        message: 'Movie updated successfully',
        movie
    });
});

app.delete('/movies/:id', async (req, res) => {

    const movie = await Movie.findByIdAndDelete(
        req.params.id
    );

    if (!movie) {
        return res.json({
            message: 'Movie not found'
        });
    }

    res.json({
        message: 'Movie deleted successfully',
        movie
    });
});

app.listen(PORT, () => {
    console.log(`server running on port ${PORT}`);
});